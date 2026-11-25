require 'spec_helper'
require_relative '../../../dominio/contenidos/catalogo'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../dominio/contenidos/series/capitulo'
require_relative '../../../dominio/contenidos/series/serie'
require_relative '../../../dominio/contenidos/series/temporada'
require_relative '../../../dominio/contenidos/series/miniserie'
require_relative '../../../dominio/errores'
require_relative '../../../persistencia/repositorio_peliculas'
require_relative '../../../persistencia/repositorio_series'
require_relative '../../../conectores/datos_de_pelicula'
require_relative '../../../conectores/datos_de_serie'
require_relative '../../../conectores/datos_de_miniserie'
require_relative '../../../doubles/proveedor_de_fecha_fijo'

describe Catalogo do
  let(:repositorio_peliculas) { instance_double(RepositorioPeliculas) }
  let(:repositorio_series) { instance_double(RepositorioSeries) }
  let(:proveedor_de_fecha) { ProveedorDeFechaFijo.new(Date.new(2026, 11, 10)) }
  let(:catalogo) do
    described_class.desde_repositorios(repositorio_peliculas, repositorio_series,
                                       proveedor_de_fecha)
  end

  it 'deberia guardar las peliculas del lote con la fecha de carga de hoy' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
    fechas_guardadas = []
    allow(repositorio_peliculas).to receive(:save) do |pelicula|
      fechas_guardadas << pelicula.created_on
    end
    datos = [DatosDePelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción'),
             DatosDePelicula.new('Up', 'nf-0002', 2009, 'Animación')]

    catalogo.registrar_lote_peliculas(datos)

    expect(fechas_guardadas).to eq [Date.new(2026, 11, 10), Date.new(2026, 11, 10)]
  end

  it 'deberia guardar la serie registrada y sus capitulos con la fecha de carga de hoy' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive_messages(buscar_con_identificador: nil,
                                                  buscar_capitulo_con_identificador: nil)
    fechas_guardadas = []
    allow(repositorio_series).to receive(:save) do |serie|
      fechas_guardadas << serie.created_on
      fechas_guardadas.concat(serie.capitulos.map(&:created_on))
    end
    capitulos = [DatosDeCapitulo.new('dark-t1-c1', 'Capitulo 1'),
                 DatosDeCapitulo.new('dark-t1-c2', 'Capitulo 2')]
    temporadas = [DatosDeTemporada.new(1, capitulos)]
    datos = DatosDeSerie.new('Dark', 'dark', '2017', 'Misterio', temporadas)

    catalogo.registrar_serie(datos)

    expect(fechas_guardadas).to eq [Date.new(2026, 11, 10)] * 3
  end

  it 'deberia guardar la miniserie registrada con la fecha de carga de hoy' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive_messages(buscar_con_identificador: nil,
                                                  buscar_capitulo_con_identificador: nil)
    guardada = nil
    allow(repositorio_series).to receive(:save) { |miniserie| guardada = miniserie }
    capitulos = [DatosDeCapitulo.new('min-001-c1', 'Aperturas')]
    datos = DatosDeMiniserie.new('Gambito de dama', 'min-001', '2020', 'Drama', capitulos)

    catalogo.registrar_miniserie(datos)

    expect(guardada).to be_a Miniserie
    expect(guardada.created_on).to eq Date.new(2026, 11, 10)
  end

  it 'deberia encontrar una miniserie por su identificador' do
    miniserie = Miniserie.new('Gambito de dama', 'min-001', '2020', 'Drama',
                              [Capitulo.new('min-001-t1-c1', 'Aperturas')])
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('min-001').and_return(miniserie)

    expect(catalogo.miniserie_con_identificador('min-001')).to be miniserie
  end

  it 'no deberia encontrar una miniserie cuando el identificador es de una serie' do
    serie = Serie.new('Dark', 'ser-007', '2017', 'Misterio', [])
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('ser-007').and_return(serie)

    expect { catalogo.miniserie_con_identificador('ser-007') }
      .to raise_error MiniserieInexistente
  end

  it 'no deberia encontrar una serie cuando el identificador es de una miniserie' do
    miniserie = Miniserie.new('Gambito de dama', 'min-001', '2020', 'Drama', [])
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('min-001').and_return(miniserie)

    expect { catalogo.serie_con_identificador('min-001') }
      .to raise_error SerieInexistente
  end

  it 'no deberia encontrar una miniserie cuando el identificador no existe' do
    allow(repositorio_series).to receive(:buscar_con_identificador)
      .with('no-existe').and_return(nil)

    expect { catalogo.miniserie_con_identificador('no-existe') }
      .to raise_error MiniserieInexistente
  end

  it 'deberia guardar el capitulo agregado a una miniserie con la fecha de hoy' do
    miniserie = Miniserie.new('Gambito de dama', 'min-001', '2020', 'Drama',
                              [Capitulo.new('min-001-t1-c1', 'Aperturas')])
    miniserie.cargada_el(Date.new(2026, 10, 1))
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive_messages(buscar_con_identificador: miniserie,
                                                  buscar_capitulo_con_identificador: nil)
    guardada = nil
    allow(repositorio_series).to receive(:save) { |contenido| guardada = contenido }
    datos = DatosDeCapitulo.new('min-001-t1-c2', 'Intercambios')

    catalogo.agregar_capitulo_a_miniserie('min-001', datos)

    expect(guardada.cantidad_de_capitulos).to eq 2
    expect(guardada.capitulos.last.created_on).to eq Date.new(2026, 11, 10)
  end

  it 'deberia guardar el capitulo agregado con la fecha de hoy sin cambiar la de la serie' do
    capitulo_viejo = Capitulo.new('dark-t1-c1', 'Capitulo 1')
    serie = Serie.new('Dark', 'dark', '2017', 'Misterio', [Temporada.new(1, [capitulo_viejo])])
    serie.cargada_el(Date.new(2026, 10, 1))
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive_messages(buscar_con_identificador: serie,
                                                  buscar_capitulo_con_identificador: nil)
    fechas_guardadas = {}
    allow(repositorio_series).to receive(:save) do |serie_guardada|
      fechas_guardadas['dark'] = serie_guardada.created_on
      serie_guardada.capitulos.each { |uno| fechas_guardadas[uno.identificador] = uno.created_on }
    end

    catalogo.agregar_capitulo_a_serie('dark', 1, DatosDeCapitulo.new('dark-t1-c2', 'Capitulo 2'))

    expect(fechas_guardadas).to eq('dark' => Date.new(2026, 10, 1),
                                   'dark-t1-c1' => Date.new(2026, 10, 1),
                                   'dark-t1-c2' => Date.new(2026, 11, 10))
  end

  it 'deberia indicar que un identificador de pelicula esta en uso' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('nf-0001').and_return(Pelicula.new('Matrix', 'nf-0001', 1999, 'Accion'))

    expect(catalogo.identificador_en_uso?('nf-0001')).to be true
  end

  it 'deberia indicar que un identificador de capitulo esta en uso' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador)
      .with('cap-012-01').and_return(Capitulo.new('cap-012-01', 'Capitulo 1'))

    expect(catalogo.identificador_en_uso?('cap-012-01')).to be true
  end

  it 'deberia encontrar una pelicula por su identificador' do
    pelicula = Pelicula.new('Matrix', 'nf-0001', 1999, 'Accion')
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('nf-0001').and_return(pelicula)

    expect(catalogo.buscar_visualizable_con_identificador('nf-0001')).to eq pelicula
  end

  it 'deberia encontrar un capitulo por su identificador' do
    capitulo = Capitulo.new('cap-012-01', 'Capitulo 1')
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador)
      .with('cap-012-01').and_return(capitulo)

    expect(catalogo.buscar_visualizable_con_identificador('cap-012-01')).to eq capitulo
  end

  it 'no deberia encontrar nada si el identificador no es de una pelicula ni de un capitulo' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)

    expect(catalogo.buscar_visualizable_con_identificador('no-existe')).to be_nil
  end

  it 'deberia rechazar capitulos cuyo identificador ya esta en uso' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador)
      .with('cap-001').and_return(Capitulo.new('cap-001', 'Capitulo 1'))
    disponible = Capitulo.new('cap-002', 'Capitulo 2')
    ocupado = Capitulo.new('cap-001', 'Capitulo 1')

    expect { catalogo.validar_disponibilidad_de([disponible, ocupado]) }
      .to raise_error CapituloRepetido
  end

  it 'deberia reunir las peliculas y las series como contenidos' do
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    serie = Serie.new('Dark', 'ser-001', '2017', 'Misterio', [])
    allow(repositorio_peliculas).to receive(:all).and_return([pelicula])
    allow(repositorio_series).to receive(:all).and_return([serie])

    expect(catalogo.todos_los_contenidos).to eq [pelicula, serie]
  end

  it 'no deberia listar las miniseries entre las series' do
    dark = Serie.new('Dark', 'ser-001', '2017', 'Misterio', [])
    gambito = Miniserie.new('Gambito de dama', 'min-001', '2020', 'Drama', [])
    allow(repositorio_series).to receive(:all).and_return([dark, gambito])

    expect(catalogo.todas_las_series).to contain_exactly(dark)
  end

  it 'deberia reunir las miniseries entre los contenidos' do
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    gambito = Miniserie.new('Gambito de dama', 'min-001', '2020', 'Drama', [])
    allow(repositorio_peliculas).to receive(:all).and_return([pelicula])
    allow(repositorio_series).to receive(:all).and_return([gambito])

    expect(catalogo.todos_los_contenidos).to contain_exactly(pelicula, gambito)
  end

  it 'deberia listar solo las miniseries' do
    dark = Serie.new('Dark', 'ser-001', '2017', 'Misterio', [])
    gambito = Miniserie.new('Gambito de dama', 'min-001', '2020', 'Drama', [])
    allow(repositorio_series).to receive(:all).and_return([dark, gambito])

    expect(catalogo.todas_las_miniseries).to contain_exactly(gambito)
  end

  describe 'buscando un contenido por su identificador' do
    it 'deberia encontrar una pelicula' do
      matrix = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
      allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(matrix)

      expect(catalogo.contenido_con_identificador('pel-001')).to eq matrix
    end

    it 'deberia encontrar una serie cuando el identificador no es de una pelicula' do
      dark = Serie.new('Dark', 'ser-001', '2017', 'Misterio', [])
      allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
      allow(repositorio_series).to receive(:buscar_con_identificador).and_return(dark)

      expect(catalogo.contenido_con_identificador('ser-001')).to eq dark
    end

    it 'deberia fallar cuando no hay ningun contenido con ese identificador' do
      allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
      allow(repositorio_series).to receive(:buscar_con_identificador).and_return(nil)

      expect { catalogo.contenido_con_identificador('no-existe') }
        .to raise_error(ContenidoInexistente, 'El contenido no existe')
    end
  end

  it 'deberia devolver los contenidos cuyo titulo coincide con la busqueda' do
    matrix = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    dark = Serie.new('Dark', 'ser-001', '2017', 'Misterio', [])
    allow(repositorio_peliculas).to receive(:all).and_return([matrix])
    allow(repositorio_series).to receive(:all).and_return([dark])

    expect(catalogo.contenidos_con_titulo('matrix')).to contain_exactly(matrix)
  end

  it 'no deberia buscar en los titulos de los capitulos' do
    secretos = Capitulo.new('cap-001', 'Secretos')
    dark = Serie.new('Dark', 'ser-001', '2017', 'Misterio', [Temporada.new(1, [secretos])])
    allow(repositorio_peliculas).to receive(:all).and_return([])
    allow(repositorio_series).to receive(:all).and_return([dark])

    expect(catalogo.contenidos_con_titulo('secretos')).to be_empty
  end
end
