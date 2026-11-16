require 'spec_helper'
require_relative '../../dominio/sistema'
require_relative '../../dominio/usuarios/usuario'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../dominio/contenidos/peliculas/pelicula'
require_relative '../../dominio/contenidos/peliculas/datos_de_pelicula'
require_relative '../../persistencia/repositorio_peliculas'
require_relative '../../dominio/contenidos/series/serie'
require_relative '../../dominio/contenidos/series/temporada'
require_relative '../../dominio/contenidos/series/capitulo'
require_relative '../../dominio/contenidos/series/datos_de_serie'
require_relative '../../dominio/contenidos/series/datos_de_temporada'
require_relative '../../dominio/contenidos/series/datos_de_capitulo'
require_relative '../../persistencia/repositorio_series'
require_relative '../../dominio/visualizaciones/visualizacion'
require_relative '../../persistencia/repositorio_visualizaciones'
require_relative '../../dominio/calificaciones/notificador'

describe Sistema do
  let(:repositorio_usuarios) { instance_double(RepositorioUsuarios) }
  let(:repositorio_peliculas) { instance_double(RepositorioPeliculas) }
  let(:repositorio_series) { instance_double(RepositorioSeries) }
  let(:repositorio_visualizaciones) { instance_double(RepositorioVisualizaciones) }
  let(:notificador) { instance_double(Notificador) }
  let(:sistema) do
    described_class.new(repositorio_usuarios, repositorio_peliculas, repositorio_series,
                        repositorio_visualizaciones, notificador)
  end

  def preparar_visualizacion
    preparar_usuario_registrado
    preparar_pelicula_existente
    preparar_guardado_de_visualizacion
  end

  def preparar_usuario_registrado
    allow(repositorio_usuarios).to receive(:buscar_con_email)
      .with('juan@test.com').and_return(Usuario.new('juan@test.com', 123, 1))
  end

  def preparar_pelicula_existente
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('pel-001').and_return(Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2))
  end

  def preparar_guardado_de_visualizacion
    allow(repositorio_visualizaciones).to receive(:buscar_de).and_return([])
    allow(repositorio_visualizaciones).to receive(:save) do |visualizacion|
      visualizacion.id = 10
      visualizacion
    end
  end

  it 'deberia buscar un usuario por chat_id' do
    usuario = Usuario.new('juan@test.com', 123)
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(123).and_return(usuario)

    expect(sistema.buscar_usuario_por_chat_id(123)).to eq(usuario)
  end

  it 'deberia devolver nil si no existe un usuario con ese chat_id' do
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(999).and_return(nil)

    expect(sistema.buscar_usuario_por_chat_id(999)).to be_nil
  end

  it 'deberia crear un usuario con email y chat_id' do
    allow(repositorio_usuarios).to receive(:save) { |usuario| usuario }

    usuario = sistema.crear_usuario('juan@test.com', 123)

    expect(usuario.email).to eq 'juan@test.com'
    expect(usuario.chat_id).to eq 123
    expect(repositorio_usuarios).to have_received(:save).with(usuario)
  end

  it 'deberia rechazar la creacion sin chat_id' do
    expect { sistema.crear_usuario('juan@test.com', nil) }
      .to raise_error(ArgumentError, 'El chat_id es obligatorio')
  end

  it 'deberia rechazar la creacion sin email' do
    expect { sistema.crear_usuario(nil, 123) }
      .to raise_error(ArgumentError, 'El email es obligatorio')
  end

  it 'deberia registrar un lote de una pelicula' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
    allow(repositorio_peliculas).to receive(:save) { |pelicula| pelicula }
    lote = [DatosDePelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')]

    resultado = sistema.registrar_lote_peliculas(lote)

    expect(resultado).to be_exitoso
    expect(resultado.aceptadas.size).to eq 1
    expect(resultado.aceptadas.first.identificador).to eq 'nf-0001'
    expect(repositorio_peliculas).to have_received(:save).with(resultado.aceptadas.first)
  end

  it 'deberia registrar las validas y rechazar las que tienen campos faltantes' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
    allow(repositorio_peliculas).to receive(:save) { |pelicula| pelicula }
    lote = [DatosDePelicula.new('Matrix', 'nf-0001', 1999, 'Accion'),
            DatosDePelicula.new(nil, 'nf-0099', 1999, 'Accion')]

    resultado = sistema.registrar_lote_peliculas(lote)

    expect(resultado).to be_parcial
    expect(resultado.aceptadas.size).to eq 1
    expect(resultado.rechazadas.size).to eq 1
    expect(resultado.rechazadas.first.posicion).to eq 1
    expect(resultado.rechazadas.first.identificador).to eq 'nf-0099'
    expect(resultado.rechazadas.first.motivo).to eq 'campos_faltantes'
  end

  it 'deberia buscar una pelicula por su identificador' do
    pelicula = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('nf-0001').and_return(pelicula)

    expect(sistema.buscar_pelicula_por_identificador('nf-0001')).to eq(pelicula)
  end

  it 'deberia buscar una serie por su identificador' do
    serie = Serie.new('Dark', 'ser-001', 2017, 'Misterio', [])
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('ser-001').and_return(serie)

    expect(sistema.buscar_serie_por_identificador('ser-001')).to eq(serie)
  end

  it 'deberia rechazar la busqueda de una serie inexistente' do
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('ser-999').and_return(nil)

    expect { sistema.buscar_serie_por_identificador('ser-999') }.to raise_error(SerieInexistente)
  end

  it 'deberia devolver todas las series' do
    series = [Serie.new('Dark', 'ser-001', 2017, 'Misterio', []),
              Serie.new('1899', 'ser-002', 2022, 'Misterio', [])]
    allow(repositorio_series).to receive(:all).and_return(series)

    expect(sistema.series).to eq(series)
  end

  it 'deberia devolver todas las peliculas' do
    peliculas = [Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción'),
                 Pelicula.new('Inception', 'nf-0002', 2010, 'Acción')]
    allow(repositorio_peliculas).to receive(:all).and_return(peliculas)

    expect(sistema.peliculas).to eq(peliculas)
  end

  it 'deberia rechazar una serie con un identificador ya existente' do
    capitulos = [DatosDeCapitulo.new('ser-007-t1-c1', 'Capitulo 1')]
    temporadas = [DatosDeTemporada.new(1, capitulos)]
    datos = DatosDeSerie.new('1899', 'ser-007', '2022', 'Misterio', temporadas)
    serie_existente = Serie.new('Dark', 'ser-007', '2017', 'Misterio', [])
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('ser-007').and_return(serie_existente)

    expect { sistema.registrar_serie(datos) }.to raise_error IdentificadorExistente
  end

  it 'deberia rechazar una serie con un capitulo cuyo identificador ya existe' do
    capitulos = [DatosDeCapitulo.new('cap-compartido', 'Capitulo 1')]
    temporadas = [DatosDeTemporada.new(1, capitulos)]
    datos = DatosDeSerie.new('Dark', 'ser-011', '2017', 'Misterio', temporadas)
    allow(repositorio_series).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador)
      .with('cap-compartido').and_return(Capitulo.new('cap-compartido', 'Otro titulo'))
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)

    expect { sistema.registrar_serie(datos) }.to raise_error CapituloRepetido
  end

  it 'deberia rechazar una serie con un capitulo cuyo identificador es de una pelicula existente' do
    capitulos = [DatosDeCapitulo.new('id-compartido', 'Capitulo 1')]
    temporadas = [DatosDeTemporada.new(1, capitulos)]
    datos = DatosDeSerie.new('Dark', 'ser-013', '2017', 'Misterio', temporadas)
    allow(repositorio_series).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('id-compartido').and_return(Pelicula.new('Matrix', 'id-compartido', 1999, 'Accion'))

    expect { sistema.registrar_serie(datos) }.to raise_error CapituloRepetido
  end

  it 'deberia registrar una serie con sus temporadas y capitulos' do
    allow(repositorio_series).to receive(:save) { |serie| serie }
    allow(repositorio_series).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    capitulos = [DatosDeCapitulo.new('ser-001-t1-c1', 'Capitulo 1')]
    temporadas = [DatosDeTemporada.new(1, capitulos)]
    datos = DatosDeSerie.new('Dark', 'ser-001', '2017', 'Misterio', temporadas)

    serie = sistema.registrar_serie(datos)

    expect(serie.titulo).to eq 'Dark'
    expect(serie.anio).to eq 2017
    expect(serie.temporadas.first.numero).to eq 1
    expect(serie.temporadas.first.capitulos.first.identificador).to eq 'ser-001-t1-c1'
    expect(repositorio_series).to have_received(:save).with(serie)
  end

  it 'deberia agregar un capitulo a una serie existente' do
    serie = Serie.new('Dark', 'ser-012', '2017', 'Misterio',
                      [Temporada.new(1, [Capitulo.new('cap-012-01', 'Capitulo 1')])])
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('ser-012').and_return(serie)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:save) { |una_serie| una_serie }

    sistema.agregar_capitulo('ser-012', 1, DatosDeCapitulo.new('cap-012-02', 'Capitulo 2'))

    expect(serie.temporadas.first.identificadores_de_capitulos).to eq %w[cap-012-01 cap-012-02]
    expect(repositorio_series).to have_received(:save).with(serie)
  end

  it 'deberia rechazar agregar un capitulo cuyo identificador ya existe en otra serie' do
    serie = Serie.new('Dark', 'ser-012', '2017', 'Misterio',
                      [Temporada.new(1, [Capitulo.new('cap-012-01', 'Capitulo 1')])])
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('ser-012').and_return(serie)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador)
      .with('cap-compartido').and_return(Capitulo.new('cap-compartido', 'Otro titulo'))
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:save)

    expect do
      sistema.agregar_capitulo('ser-012', 1, DatosDeCapitulo.new('cap-compartido', 'Capitulo 2'))
    end.to raise_error CapituloRepetido
    expect(repositorio_series).not_to have_received(:save)
  end

  it 'deberia rechazar agregar un capitulo cuyo identificador es de una pelicula' do
    serie = Serie.new('Dark', 'ser-012', '2017', 'Misterio',
                      [Temporada.new(1, [Capitulo.new('cap-012-01', 'Capitulo 1')])])
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('ser-012').and_return(serie)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('nf-0001').and_return(Pelicula.new('Matrix', 'nf-0001', 1999, 'Accion'))
    allow(repositorio_series).to receive(:save)

    expect do
      sistema.agregar_capitulo('ser-012', 1, DatosDeCapitulo.new('nf-0001', 'Capitulo 2'))
    end.to raise_error CapituloRepetido
    expect(repositorio_series).not_to have_received(:save)
  end

  it 'deberia rechazar agregar un capitulo a una serie que no existe' do
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('ser-inexistente').and_return(nil)
    allow(repositorio_series).to receive(:save)

    expect do
      sistema.agregar_capitulo('ser-inexistente', 1, DatosDeCapitulo.new('cap-999-01', 'Cap 1'))
    end.to raise_error SerieInexistente
    expect(repositorio_series).not_to have_received(:save)
  end

  it 'deberia rechazar un lote de mas de 100 peliculas sin guardar ninguna' do
    lote = (1..101).map { |numero| DatosDePelicula.new('Matrix', "nf-#{numero}", 1999, 'Accion') }

    expect { sistema.registrar_lote_peliculas(lote) }
      .to raise_error(LoteDemasiadoGrande,
                      'No se pueden dar de alta más de 100 películas en un lote')
  end

  it 'deberia rechazar un lote vacio' do
    expect { sistema.registrar_lote_peliculas([]) }
      .to raise_error(LoteVacio, 'El lote no puede estar vacío')
  end

  it 'deberia rechazar una visualizacion de un usuario no registrado' do
    allow(repositorio_usuarios).to receive(:buscar_con_email)
      .with('desconocido@test.com').and_return(nil)

    expect { sistema.registrar_visualizacion('desconocido@test.com', 'pel-001') }
      .to raise_error(UsuarioNoRegistrado, 'El usuario no está registrado')
  end

  it 'deberia rechazar una visualizacion de un visualizable inexistente' do
    allow(repositorio_usuarios).to receive(:buscar_con_email)
      .with('juan@test.com').and_return(Usuario.new('juan@test.com', 123, 1))
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('pel-999').and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador)
      .with('pel-999').and_return(nil)

    expect { sistema.registrar_visualizacion('juan@test.com', 'pel-999') }
      .to raise_error(VisualizableInexistente, 'Visualizable inexistente')
  end

  it 'deberia registrar y persistir la visualizacion' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    allow(repositorio_usuarios).to receive(:buscar_con_email)
      .with('juan@test.com').and_return(usuario)
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('pel-001').and_return(pelicula)
    allow(repositorio_visualizaciones).to receive(:buscar_de).and_return([])
    allow(repositorio_visualizaciones).to receive(:save) do |visualizacion|
      visualizacion.id = 10
      visualizacion
    end
    allow(notificador).to receive(:pedir_calificacion)

    visualizacion = sistema.registrar_visualizacion('juan@test.com', 'pel-001')

    expect(visualizacion.usuario).to eq usuario
    expect(visualizacion.visualizable).to eq pelicula
    expect(visualizacion.id).to eq 10
    expect(repositorio_visualizaciones).to have_received(:save).with(visualizacion)
  end

  it 'deberia registrar la visualizacion de un capitulo' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    capitulo = Capitulo.new('cap-001-01', 'Capitulo 1')
    allow(repositorio_usuarios).to receive(:buscar_con_email)
      .with('juan@test.com').and_return(usuario)
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('cap-001-01').and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador)
      .with('cap-001-01').and_return(capitulo)
    preparar_guardado_de_visualizacion
    allow(notificador).to receive(:pedir_calificacion)

    visualizacion = sistema.registrar_visualizacion('juan@test.com', 'cap-001-01')

    expect(visualizacion.visualizable).to eq capitulo
    expect(repositorio_visualizaciones).to have_received(:save).with(visualizacion)
  end

  it 'deberia pedir la calificacion de la visualizacion ya persistida' do
    preparar_visualizacion
    pedido_recibido = nil
    id_al_pedir = nil
    allow(notificador).to receive(:pedir_calificacion) do |pedido|
      pedido_recibido = pedido
      id_al_pedir = pedido.visualizacion.id
    end

    visualizacion = sistema.registrar_visualizacion('juan@test.com', 'pel-001')

    expect(pedido_recibido.visualizacion).to eq visualizacion
    expect(pedido_recibido.chat_id).to eq 123
    expect(id_al_pedir).to eq 10
  end

  it 'deberia registrar la visualizacion aunque no se pueda pedir la calificacion' do
    preparar_visualizacion
    allow(notificador).to receive(:pedir_calificacion).and_raise(ErrorAlNotificar)

    visualizacion = sistema.registrar_visualizacion('juan@test.com', 'pel-001')

    expect(visualizacion.id).to eq 10
    expect(repositorio_visualizaciones).to have_received(:save).with(visualizacion)
  end

  it 'deberia calificar y persistir la visualizacion' do
    visualizacion = Visualizacion.new(Usuario.new('juan@test.com', 123, 1),
                                      Pelicula.new('Matrix', 'pel-001', 1999, 'Accion', 2), 10)
    allow(repositorio_visualizaciones).to receive(:find).with(10).and_return(visualizacion)
    allow(repositorio_visualizaciones).to receive(:save)

    sistema.registrar_calificacion(10, 4)

    expect(repositorio_visualizaciones).to have_received(:save).with(visualizacion)
    expect(visualizacion.calificacion).to eq 4
  end

  it 'deberia descartar la calificacion cuando el usuario elige no calificar' do
    visualizacion = Visualizacion.new(Usuario.new('juan@test.com', 123, 1),
                                      Pelicula.new('Matrix', 'pel-001', 1999, 'Accion', 2), 10)
    allow(repositorio_visualizaciones).to receive(:find).with(10).and_return(visualizacion)
    allow(repositorio_visualizaciones).to receive(:save)

    sistema.registrar_calificacion(10, 'no')

    expect(repositorio_visualizaciones).to have_received(:save).with(visualizacion)
    expect(visualizacion.estado).to eq 'descartada'
  end

  it 'deberia rechazar la respuesta invalida y volver a pedir la calificacion' do
    visualizacion = Visualizacion.new(Usuario.new('juan@test.com', 123, 1),
                                      Pelicula.new('Matrix', 'pel-001', 1999, 'Accion', 2), 10)
    allow(repositorio_visualizaciones).to receive(:find).with(10).and_return(visualizacion)
    allow(repositorio_visualizaciones).to receive(:save)
    pedido_recibido = nil
    allow(notificador).to receive(:pedir_calificacion) { |pedido| pedido_recibido = pedido }

    expect { sistema.registrar_calificacion(10, 6) }.to raise_error(ErrorDeCalificacion)
    expect(pedido_recibido.visualizacion).to eq visualizacion
  end

  it 'no deberia persistir una respuesta invalida' do
    visualizacion = Visualizacion.new(Usuario.new('juan@test.com', 123, 1),
                                      Pelicula.new('Matrix', 'pel-001', 1999, 'Accion', 2), 10)
    allow(repositorio_visualizaciones).to receive(:find).with(10).and_return(visualizacion)
    allow(repositorio_visualizaciones).to receive(:save)
    allow(notificador).to receive(:pedir_calificacion)

    expect { sistema.registrar_calificacion(10, 6) }.to raise_error(ErrorDeCalificacion)
    expect(repositorio_visualizaciones).not_to have_received(:save)
  end

  it 'no deberia pedir la calificacion si el usuario ya respondio esa pelicula' do
    preparar_visualizacion
    anterior = Visualizacion.new(Usuario.new('juan@test.com', 123, 1),
                                 Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2), 9)
    anterior.registrar_calificacion(4)
    allow(repositorio_visualizaciones).to receive(:buscar_de).and_return([anterior])
    allow(notificador).to receive(:pedir_calificacion)

    sistema.registrar_visualizacion('juan@test.com', 'pel-001')

    expect(notificador).not_to have_received(:pedir_calificacion)
  end

  it 'deberia devolver la calificacion pendiente mas reciente del usuario' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    reciente = Visualizacion.new(usuario, pelicula, 11)
    vieja = Visualizacion.new(usuario, pelicula, 10)
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(123).and_return(usuario)
    allow(repositorio_visualizaciones).to receive(:pendientes_de).with(usuario)
                                                                 .and_return([reciente, vieja])
    allow(repositorio_visualizaciones).to receive(:buscar_de).and_return([])

    expect(sistema.calificacion_pendiente(123)).to eq reciente
  end

  it 'no deberia devolver como pendiente una visualizacion de un contenido ya respondido' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    respondida = Visualizacion.new(usuario, pelicula, 10)
    respondida.registrar_calificacion(4)
    sin_pedido = Visualizacion.new(usuario, pelicula, 11)
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(123).and_return(usuario)
    allow(repositorio_visualizaciones).to receive(:pendientes_de).with(usuario)
                                                                 .and_return([sin_pedido])
    allow(repositorio_visualizaciones).to receive(:buscar_de).with(usuario, pelicula)
                                                             .and_return([respondida, sin_pedido])
    expect(sistema.calificacion_pendiente(123)).to be_nil
  end

  it 'no deberia devolver calificacion pendiente para un chat sin usuario registrado' do
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(999).and_return(nil)

    expect(sistema.calificacion_pendiente(999)).to be_nil
  end

  it 'deberia registrar la visualizacion aunque el mail venga con mayusculas' do
    preparar_visualizacion
    allow(notificador).to receive(:pedir_calificacion)

    visualizacion = sistema.registrar_visualizacion('Juan@Test.com', 'pel-001')

    expect(visualizacion.usuario.email).to eq 'juan@test.com'
  end

  it 'deberia registrar la visualizacion aunque el mail venga con espacios' do
    preparar_visualizacion
    allow(notificador).to receive(:pedir_calificacion)

    visualizacion = sistema.registrar_visualizacion('  juan@test.com  ', 'pel-001')

    expect(visualizacion.usuario.email).to eq 'juan@test.com'
  end

  it 'deberia buscar una visualizacion por su id' do
    visualizacion = Visualizacion.new(Usuario.new('juan@test.com', 123, 1),
                                      Pelicula.new('Matrix', 'pel-001', 1999, 'Accion', 2), 42)
    allow(repositorio_visualizaciones).to receive(:find).with(42).and_return(visualizacion)

    expect(sistema.buscar_visualizacion(42)).to eq visualizacion
  end

  it 'deberia rechazar la busqueda de una visualizacion inexistente' do
    error = ObjectNotFound.new('Visualizacion', 999)
    allow(repositorio_visualizaciones).to receive(:find).with(999).and_raise(error)

    expect { sistema.buscar_visualizacion(999) }.to raise_error(VisualizacionInexistente)
  end

  it 'deberia devolver las visualizaciones de un usuario buscandolo por su mail normalizado' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    visualizacion = Visualizacion.new(usuario,
                                      Pelicula.new('Matrix', 'pel-001', 1999, 'Accion', 2), 42)
    allow(repositorio_usuarios).to receive(:buscar_con_email).with('juan@test.com')
                                                             .and_return(usuario)
    allow(repositorio_visualizaciones).to receive(:de_usuario).with(usuario)
                                                              .and_return([visualizacion])

    expect(sistema.visualizaciones_de('  Juan@Test.com  ')).to eq [visualizacion]
  end

  it 'deberia devolver una lista vacia de visualizaciones para un mail no registrado' do
    allow(repositorio_usuarios).to receive(:buscar_con_email).with('nadie@test.com')
                                                             .and_return(nil)

    expect(sistema.visualizaciones_de('nadie@test.com')).to eq []
  end
end
