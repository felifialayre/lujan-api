require 'spec_helper'
require 'date'
require_relative '../../../dominio/visualizaciones/visualizaciones'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/usuarios/clientes'
require_relative '../../../dominio/contenidos/catalogo'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../dominio/contenidos/series/capitulo'
require_relative '../../../dominio/calificaciones/notificador'
require_relative '../../../persistencia/repositorio_visualizaciones'
require_relative '../../../doubles/proveedor_de_fecha_fijo'

describe Visualizaciones do
  let(:repositorio) { instance_double(RepositorioVisualizaciones) }
  let(:clientes) { instance_double(Clientes) }
  let(:catalogo) { instance_double(Catalogo) }
  let(:notificador) { instance_double(Notificador) }
  let(:proveedor_de_fecha) { ProveedorDeFechaFijo.new(Date.new(2026, 11, 17)) }
  let(:visualizaciones) do
    described_class.new(repositorio, clientes, catalogo, notificador, proveedor_de_fecha)
  end

  let(:usuario) { Usuario.new('juan@test.com', 123, 1) }
  let(:pelicula) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2) }

  def preparar_cliente_registrado
    allow(clientes).to receive(:con_mail).with('juan@test.com').and_return(usuario)
  end

  def preparar_pelicula_existente
    allow(catalogo).to receive(:buscar_con_identificador).with('pel-001').and_return(pelicula)
  end

  def preparar_guardado
    allow(repositorio).to receive(:buscar_de).and_return([])
    allow(repositorio).to receive(:save) do |visualizacion|
      visualizacion.id = 10
      visualizacion
    end
  end

  def preparar_visualizacion
    preparar_cliente_registrado
    preparar_pelicula_existente
    preparar_guardado
  end

  def visualizacion_calificable
    Visualizacion.new(usuario, pelicula, 10)
  end

  it 'deberia rechazar una visualizacion de un usuario no registrado' do
    allow(clientes).to receive(:con_mail).with('desconocido@test.com').and_return(nil)

    expect { visualizaciones.registrar('desconocido@test.com', 'pel-001') }
      .to raise_error(UsuarioNoRegistrado, 'El usuario no está registrado')
  end

  it 'deberia rechazar una visualizacion de un visualizable inexistente' do
    preparar_cliente_registrado
    allow(catalogo).to receive(:buscar_con_identificador).with('pel-999').and_return(nil)

    expect { visualizaciones.registrar('juan@test.com', 'pel-999') }
      .to raise_error(VisualizableInexistente, 'Visualizable inexistente')
  end

  it 'deberia registrar y persistir la visualizacion' do
    preparar_visualizacion
    allow(notificador).to receive(:pedir_calificacion)

    visualizacion = visualizaciones.registrar('juan@test.com', 'pel-001')

    expect(visualizacion.usuario).to eq usuario
    expect(visualizacion.visualizable).to eq pelicula
    expect(visualizacion.id).to eq 10
    expect(repositorio).to have_received(:save).with(visualizacion)
  end

  it 'deberia registrar la visualizacion de un capitulo' do
    capitulo = Capitulo.new('cap-001-01', 'Capitulo 1')
    preparar_cliente_registrado
    allow(catalogo).to receive(:buscar_con_identificador).with('cap-001-01').and_return(capitulo)
    preparar_guardado
    allow(notificador).to receive(:pedir_calificacion)

    visualizacion = visualizaciones.registrar('juan@test.com', 'cap-001-01')

    expect(visualizacion.visualizable).to eq capitulo
    expect(repositorio).to have_received(:save).with(visualizacion)
  end

  it 'deberia pedir la calificacion de la visualizacion ya persistida' do
    preparar_visualizacion
    pedido_recibido = nil
    id_al_pedir = nil
    allow(notificador).to receive(:pedir_calificacion) do |pedido|
      pedido_recibido = pedido
      id_al_pedir = pedido.visualizacion.id
    end

    visualizacion = visualizaciones.registrar('juan@test.com', 'pel-001')

    expect(pedido_recibido.visualizacion).to eq visualizacion
    expect(pedido_recibido.chat_id).to eq 123
    expect(id_al_pedir).to eq 10
  end

  it 'deberia registrar la visualizacion aunque no se pueda pedir la calificacion' do
    preparar_visualizacion
    allow(notificador).to receive(:pedir_calificacion).and_raise(ErrorAlNotificar)

    visualizacion = visualizaciones.registrar('juan@test.com', 'pel-001')

    expect(visualizacion.id).to eq 10
    expect(repositorio).to have_received(:save).with(visualizacion)
  end

  it 'no deberia pedir la calificacion si el usuario ya respondio esa pelicula' do
    preparar_visualizacion
    anterior = Visualizacion.new(usuario, pelicula, 9)
    anterior.registrar_calificacion(4, Date.new(2026, 11, 17))
    allow(repositorio).to receive(:buscar_de).and_return([anterior])
    allow(notificador).to receive(:pedir_calificacion)

    visualizaciones.registrar('juan@test.com', 'pel-001')

    expect(notificador).not_to have_received(:pedir_calificacion)
  end

  it 'deberia calificar y persistir la visualizacion' do
    visualizacion = visualizacion_calificable
    allow(repositorio).to receive(:find).with(10).and_return(visualizacion)
    allow(repositorio).to receive(:save)

    visualizaciones.calificar(10, 4)

    expect(repositorio).to have_received(:save).with(visualizacion)
    expect(visualizacion.calificacion).to eq 4
  end

  it 'deberia descartar la calificacion cuando el usuario elige no calificar' do
    visualizacion = visualizacion_calificable
    allow(repositorio).to receive(:find).with(10).and_return(visualizacion)
    allow(repositorio).to receive(:save)

    visualizaciones.calificar(10, 'no')

    expect(repositorio).to have_received(:save).with(visualizacion)
    expect(visualizacion.estado).to eq 'descartada'
  end

  it 'deberia rechazar la respuesta invalida y volver a pedir la calificacion' do
    visualizacion = visualizacion_calificable
    allow(repositorio).to receive(:find).with(10).and_return(visualizacion)
    allow(repositorio).to receive(:save)
    pedido_recibido = nil
    allow(notificador).to receive(:pedir_calificacion) { |pedido| pedido_recibido = pedido }

    expect { visualizaciones.calificar(10, 6) }.to raise_error(ErrorDeCalificacion)
    expect(pedido_recibido.visualizacion).to eq visualizacion
  end

  it 'no deberia persistir una respuesta invalida' do
    visualizacion = visualizacion_calificable
    allow(repositorio).to receive(:find).with(10).and_return(visualizacion)
    allow(repositorio).to receive(:save)
    allow(notificador).to receive(:pedir_calificacion)

    expect { visualizaciones.calificar(10, 6) }.to raise_error(ErrorDeCalificacion)
    expect(repositorio).not_to have_received(:save)
  end

  it 'deberia devolver la calificacion pendiente mas reciente del usuario' do
    reciente = Visualizacion.new(usuario, pelicula, 11)
    vieja = Visualizacion.new(usuario, pelicula, 10)
    allow(clientes).to receive(:cliente_con_chat_id).with(123).and_return(usuario)
    allow(repositorio).to receive(:pendientes_de).with(usuario).and_return([reciente, vieja])
    allow(repositorio).to receive(:buscar_de).and_return([])

    expect(visualizaciones.calificacion_pendiente(123)).to eq reciente
  end

  it 'no deberia devolver como pendiente una visualizacion de un contenido ya respondido' do
    respondida = Visualizacion.new(usuario, pelicula, 10)
    respondida.registrar_calificacion(4, Date.new(2026, 11, 17))
    sin_pedido = Visualizacion.new(usuario, pelicula, 11)
    allow(clientes).to receive(:cliente_con_chat_id).with(123).and_return(usuario)
    allow(repositorio).to receive(:pendientes_de).with(usuario).and_return([sin_pedido])
    allow(repositorio).to receive(:buscar_de).with(usuario, pelicula)
                                             .and_return([respondida, sin_pedido])

    expect(visualizaciones.calificacion_pendiente(123)).to be_nil
  end

  it 'no deberia devolver calificacion pendiente para un chat sin usuario registrado' do
    allow(clientes).to receive(:cliente_con_chat_id).with(999).and_return(nil)

    expect(visualizaciones.calificacion_pendiente(999)).to be_nil
  end

  it 'deberia buscar una visualizacion por su id' do
    visualizacion = Visualizacion.new(usuario, pelicula, 42)
    allow(repositorio).to receive(:find).with(42).and_return(visualizacion)

    expect(visualizaciones.visualizacion_con_id(42)).to eq visualizacion
  end

  it 'deberia rechazar la busqueda de una visualizacion inexistente' do
    allow(repositorio).to receive(:find).with(999)
                                        .and_raise(ObjectNotFound.new('Visualizacion', 999))

    expect { visualizaciones.visualizacion_con_id(999) }
      .to raise_error(VisualizacionInexistente)
  end

  it 'deberia devolver las visualizaciones de un cliente' do
    visualizacion = Visualizacion.new(usuario, pelicula, 42)
    preparar_cliente_registrado
    allow(repositorio).to receive(:de_usuario).with(usuario).and_return([visualizacion])

    expect(visualizaciones.de_cliente('juan@test.com')).to eq [visualizacion]
  end

  it 'deberia devolver una lista vacia de visualizaciones para un mail no registrado' do
    allow(clientes).to receive(:con_mail).with('nadie@test.com').and_return(nil)

    expect(visualizaciones.de_cliente('nadie@test.com')).to eq []
  end

  it 'deberia devolver las visualizaciones calificadas' do
    calificada = visualizacion_calificable
    calificada.calificar(4, Date.new(2026, 11, 17))
    allow(repositorio).to receive(:calificadas).and_return([calificada])

    expect(visualizaciones.calificadas).to eq [calificada]
  end

  it 'deberia guardar la fecha de hoy al calificar' do
    visualizacion = visualizacion_calificable
    allow(repositorio).to receive(:find).with(10).and_return(visualizacion)
    allow(repositorio).to receive(:save)

    visualizaciones.calificar(10, 4)

    expect(visualizacion.fecha_de_calificacion).to eq Date.new(2026, 11, 17)
  end
end
