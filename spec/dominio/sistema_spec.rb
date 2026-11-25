require 'spec_helper'
require_relative '../../dominio/sistema'
require_relative '../../dominio/usuarios/usuario'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../dominio/contenidos/peliculas/pelicula'
require_relative '../../conectores/datos_de_pelicula'
require_relative '../../persistencia/repositorio_peliculas'
require_relative '../../dominio/contenidos/series/serie'
require_relative '../../dominio/contenidos/series/miniserie'
require_relative '../../dominio/contenidos/series/temporada'
require_relative '../../dominio/contenidos/series/capitulo'
require_relative '../../conectores/datos_de_serie'
require_relative '../../conectores/datos_de_miniserie'
require_relative '../../conectores/datos_de_temporada'
require_relative '../../conectores/datos_de_capitulo'
require_relative '../../persistencia/repositorio_series'
require_relative '../../dominio/visualizaciones/visualizacion'
require_relative '../../persistencia/repositorio_visualizaciones'
require_relative '../../persistencia/repositorio_mi_lista'
require_relative '../../dominio/mi_lista/mi_lista'
require_relative '../../persistencia/repositorios'
require_relative '../../dominio/calificaciones/notificador'
require_relative '../../doubles/proveedor_de_fecha_fijo'
require_relative '../../doubles/proveedor_de_detalles_en_memoria'
require_relative '../../dominio/contenidos/informacion_de_omdb'

describe Sistema do
  let(:repositorio_usuarios) { instance_double(RepositorioUsuarios) }
  let(:repositorio_peliculas) { instance_double(RepositorioPeliculas) }
  let(:repositorio_series) { instance_double(RepositorioSeries) }
  let(:repositorio_visualizaciones) { instance_double(RepositorioVisualizaciones) }
  let(:repositorio_mi_lista) { instance_double(RepositorioMiLista) }
  let(:notificador) { instance_double(Notificador) }
  let(:proveedor_de_fecha) { ProveedorDeFechaFijo.new(Date.new(2026, 11, 15)) }
  let(:repositorios) do
    Repositorios.new(repositorio_usuarios, repositorio_peliculas,
                     repositorio_series, repositorio_visualizaciones, repositorio_mi_lista)
  end
  let(:proveedor_de_detalles) { ProveedorDeDetallesEnMemoria.new }
  let(:sistema) do
    described_class.new(repositorios, notificador, proveedor_de_fecha, proveedor_de_detalles)
  end

  it 'deberia devolver los detalles de un contenido del catalogo' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .and_return(Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción'))
    proveedor_de_detalles.informacion_para('Matrix',
                                           InformacionDeOmdb.new('Lana Wachowski', nil, nil,
                                                                 nil, nil))

    detalle = sistema.detalles_de('pel-001')

    expect(detalle.titulo).to eq 'Matrix'
    expect(detalle.datos.map(&:valor)).to eq ['Lana Wachowski']
  end

  it 'deberia devolver las novedades de la semana a un cliente registrado' do
    pelicula = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')
    pelicula.created_on = Date.new(2026, 11, 12)
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id)
      .with(123).and_return(Usuario.new('juan@test.com', 123))
    allow(repositorio_peliculas).to receive(:all).and_return([pelicula])
    allow(repositorio_series).to receive(:all).and_return([])

    expect(sistema.novedades(123)).to eq [pelicula]
  end

  it 'deberia rechazar las novedades para un cliente no registrado' do
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(999).and_return(nil)

    expect { sistema.novedades(999) }.to raise_error(UsuarioNoRegistrado)
  end

  it 'deberia sugerir contenidos a un cliente registrado' do
    pelicula = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')
    pelicula.created_on = Date.new(2026, 11, 12)
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id)
      .with(123).and_return(Usuario.new('juan@test.com', 123))
    allow(repositorio_peliculas).to receive(:all).and_return([pelicula])
    allow(repositorio_series).to receive(:all).and_return([])
    allow(repositorio_visualizaciones).to receive_messages(calificadas: [], de_usuario: [])

    expect(sistema.sugerencias(123)).to eq [pelicula]
  end

  it 'deberia rechazar las sugerencias para un cliente no registrado' do
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(999).and_return(nil)

    expect { sistema.sugerencias(999) }.to raise_error(UsuarioNoRegistrado)
  end

  it 'deberia rechazar la visualizacion de un cliente no registrado' do
    allow(repositorio_usuarios).to receive(:buscar_con_email).with('nadie@test.com').and_return(nil)

    expect { sistema.registrar_visualizacion('nadie@test.com', 'pel-001') }
      .to raise_error(UsuarioNoRegistrado)
  end

  it 'deberia agregar un contenido a mi lista de un cliente registrado' do
    cliente = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(123).and_return(cliente)
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('pel-001').and_return(pelicula)
    allow(repositorio_visualizaciones).to receive(:de_usuario).with(cliente).and_return([])
    allow(repositorio_mi_lista).to receive(:de_cliente)
      .with(cliente).and_return(MiLista.new(cliente))
    allow(repositorio_mi_lista).to receive(:save)

    expect(sistema.agregar_a_lista_de_cliente(123, 'pel-001')).to eq pelicula
    expect(repositorio_mi_lista).to have_received(:save)
      .with(having_attributes(contenidos: [pelicula]))
  end

  it 'deberia sacar un contenido de mi lista de un cliente registrado' do
    cliente = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(123).and_return(cliente)
    allow(repositorio_mi_lista).to receive(:de_cliente)
      .with(cliente).and_return(MiLista.new(cliente, [pelicula]))
    allow(repositorio_mi_lista).to receive(:save)

    sistema.sacar_de_lista_de_cliente(123, 'pel-001')

    expect(repositorio_mi_lista).to have_received(:save).with(having_attributes(contenidos: []))
  end

  it 'deberia devolver mi lista de un cliente registrado' do
    cliente = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(123).and_return(cliente)
    allow(repositorio_mi_lista).to receive(:de_cliente)
      .with(cliente).and_return(MiLista.new(cliente, [pelicula]))

    expect(sistema.lista_de_cliente(123).contenidos).to eq [pelicula]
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
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(123).and_return(nil)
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

  it 'deberia buscar una miniserie por su identificador' do
    miniserie = Miniserie.new('Gambito de dama', 'min-001', 2020, 'Drama', [])
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('min-001').and_return(miniserie)

    expect(sistema.buscar_miniserie_por_identificador('min-001')).to eq(miniserie)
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

  it 'deberia devolver todas las miniseries' do
    gambito = Miniserie.new('Gambito de dama', 'min-001', 2020, 'Drama', [])
    allow(repositorio_series).to receive(:all)
      .and_return([Serie.new('Dark', 'ser-001', 2017, 'Misterio', []), gambito])

    expect(sistema.miniseries).to contain_exactly(gambito)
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

  it 'deberia registrar una miniserie con sus capitulos' do
    allow(repositorio_series).to receive(:save) { |miniserie| miniserie }
    allow(repositorio_series).to receive_messages(buscar_con_identificador: nil,
                                                  buscar_capitulo_con_identificador: nil)
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    capitulos = [DatosDeCapitulo.new('min-001-c1', 'Aperturas')]
    datos = DatosDeMiniserie.new('Gambito de dama', 'min-001', '2020', 'Drama', capitulos)

    miniserie = sistema.registrar_miniserie(datos)

    expect(miniserie.titulo).to eq 'Gambito de dama'
    expect(miniserie.capitulos.first.identificador).to eq 'min-001-c1'
    expect(repositorio_series).to have_received(:save).with(miniserie)
  end

  it 'deberia agregar un capitulo a una miniserie existente' do
    miniserie = Miniserie.new('Gambito de dama', 'min-001', '2020', 'Drama',
                              [Capitulo.new('min-001-t1-c1', 'Aperturas')])
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('min-001').and_return(miniserie)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:save) { |una_miniserie| una_miniserie }
    datos = DatosDeCapitulo.new('min-001-t1-c2', 'Intercambios')

    sistema.agregar_capitulo_a_miniserie('min-001', datos)

    expect(miniserie.capitulos.map(&:identificador))
      .to eq %w[min-001-t1-c1 min-001-t1-c2]
    expect(repositorio_series).to have_received(:save).with(miniserie)
  end

  it 'deberia agregar un capitulo a una serie existente' do
    serie = Serie.new('Dark', 'ser-012', '2017', 'Misterio',
                      [Temporada.new(1, [Capitulo.new('cap-012-01', 'Capitulo 1')])])
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('ser-012').and_return(serie)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:save) { |una_serie| una_serie }

    sistema.agregar_capitulo_a_serie('ser-012', 1, DatosDeCapitulo.new('cap-012-02', 'Capitulo 2'))

    expect(serie.temporadas.first.capitulos.map(&:identificador))
      .to eq %w[cap-012-01 cap-012-02]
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
      datos = DatosDeCapitulo.new('cap-compartido', 'Capitulo 2')
      sistema.agregar_capitulo_a_serie('ser-012', 1, datos)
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
      sistema.agregar_capitulo_a_serie('ser-012', 1, DatosDeCapitulo.new('nf-0001', 'Capitulo 2'))
    end.to raise_error CapituloRepetido
    expect(repositorio_series).not_to have_received(:save)
  end

  it 'deberia rechazar agregar un capitulo a una serie que no existe' do
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('ser-inexistente').and_return(nil)
    allow(repositorio_series).to receive(:save)

    expect do
      datos = DatosDeCapitulo.new('cap-999-01', 'Cap 1')
      sistema.agregar_capitulo_a_serie('ser-inexistente', 1, datos)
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

  it 'deberia devolver el informe de likes de la semana' do
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    calificada = Visualizacion.new(Usuario.new('juan@test.com', 123, 1), pelicula)
    calificada.calificar(4, Date.new(2026, 11, 15))
    allow(repositorio_peliculas).to receive(:all).and_return([pelicula])
    allow(repositorio_series).to receive(:all).and_return([])
    allow(repositorio_visualizaciones).to receive(:calificadas).and_return([calificada])

    informe = sistema.likes_semanales

    expect(informe.desde).to eq Date.new(2026, 11, 8)
    expect(informe.hasta).to eq Date.new(2026, 11, 15)
    expect(informe.registros.map(&:likes)).to eq [1]
  end

  it 'deberia buscar contenidos por titulo para un cliente registrado' do
    matrix = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id)
      .with(123).and_return(Usuario.new('juan@test.com', 123))
    allow(repositorio_peliculas).to receive(:all).and_return([matrix])
    allow(repositorio_series).to receive(:all).and_return([])

    expect(sistema.buscar_contenidos(123, 'matrix')).to eq [matrix]
  end

  it 'deberia rechazar la busqueda de un cliente no registrado' do
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(999).and_return(nil)

    expect { sistema.buscar_contenidos(999, 'matrix') }.to raise_error(UsuarioNoRegistrado)
  end
end
