require 'spec_helper'
require_relative '../../../dominio/mi_lista/listas'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/usuarios/clientes'
require_relative '../../../dominio/contenidos/catalogo'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../dominio/visualizaciones/visualizaciones'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../persistencia/repositorio_mi_lista'

describe Listas do
  let(:repositorio) { instance_double(RepositorioMiLista) }
  let(:clientes) { instance_double(Clientes) }
  let(:catalogo) { instance_double(Catalogo) }
  let(:visualizaciones) { instance_double(Visualizaciones) }
  let(:listas) { described_class.new(repositorio, clientes, catalogo, visualizaciones) }

  let(:cliente) { Usuario.new('juan@test.com', 123, 1) }
  let(:pelicula) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }

  def preparar_pelicula(vistos: [])
    allow(clientes).to receive(:registrado_con_chat_id).with(123).and_return(cliente)
    allow(catalogo).to receive(:contenido_con_identificador).with('pel-001').and_return(pelicula)
    preparar_vistos(vistos)
  end

  def preparar_vistos(vistos)
    vistas = vistos.map { |visto| Visualizacion.new(cliente, visto) }
    allow(visualizaciones).to receive(:de_usuario).with(cliente).and_return(vistas)
  end

  def preparar_mi_lista
    allow(repositorio).to receive(:de_cliente).with(cliente).and_return(MiLista.new(cliente))
    allow(repositorio).to receive(:save)
  end

  it 'deberia agregar el contenido a mi lista del cliente y guardarla' do
    preparar_pelicula
    preparar_mi_lista

    expect(listas.agregar_a_lista_de_cliente(123, 'pel-001')).to eq pelicula
    expect(repositorio).to have_received(:save).with(having_attributes(contenidos: [pelicula]))
  end

  it 'no deberia guardar mi lista cuando el cliente ya vio el contenido' do
    preparar_pelicula(vistos: [pelicula])
    preparar_mi_lista

    expect { listas.agregar_a_lista_de_cliente(123, 'pel-001') }.to raise_error(ContenidoYaVisto)
    expect(repositorio).not_to have_received(:save)
  end

  it 'deberia devolver mi lista del cliente' do
    mi_lista = MiLista.new(cliente, [pelicula])
    allow(clientes).to receive(:registrado_con_chat_id).with(123).and_return(cliente)
    allow(repositorio).to receive(:de_cliente).with(cliente).and_return(mi_lista)

    expect(listas.lista_de_cliente(123)).to eq mi_lista
  end

  it 'deberia rechazar a un cliente no registrado' do
    allow(clientes).to receive(:registrado_con_chat_id).with(999).and_raise(UsuarioNoRegistrado)

    expect { listas.agregar_a_lista_de_cliente(999, 'pel-001') }
      .to raise_error(UsuarioNoRegistrado)
  end

  it 'deberia rechazar la lista de un cliente no registrado' do
    allow(clientes).to receive(:registrado_con_chat_id).with(999).and_raise(UsuarioNoRegistrado)

    expect { listas.lista_de_cliente(999) }.to raise_error(UsuarioNoRegistrado)
  end

  it 'deberia sacar el contenido de mi lista del cliente y guardarla' do
    allow(clientes).to receive(:registrado_con_chat_id).with(123).and_return(cliente)
    allow(repositorio).to receive(:de_cliente)
      .with(cliente).and_return(MiLista.new(cliente, [pelicula]))
    allow(repositorio).to receive(:save)

    listas.sacar_de_lista_de_cliente(123, 'pel-001')

    expect(repositorio).to have_received(:save).with(having_attributes(contenidos: []))
  end

  it 'deberia rechazar que un cliente no registrado saque de su lista' do
    allow(clientes).to receive(:registrado_con_chat_id).with(999).and_raise(UsuarioNoRegistrado)

    expect { listas.sacar_de_lista_de_cliente(999, 'pel-001') }
      .to raise_error(UsuarioNoRegistrado)
  end
end
