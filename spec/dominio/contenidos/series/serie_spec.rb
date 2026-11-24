require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/serie'
require_relative '../../../../dominio/contenidos/series/temporada'
require_relative '../../../../dominio/contenidos/series/capitulo'
require_relative '../../../../conectores/datos_de_serie'
require_relative '../../../../conectores/datos_de_temporada'
require_relative '../../../../conectores/datos_de_capitulo'
require_relative '../../../../dominio/errores'
require_relative '../../../../dominio/contenidos/informacion_de_omdb'

describe Serie do
  it 'deberia exponer sus datos y sus temporadas' do
    temporada = Temporada.new(1, [Capitulo.new('ser-001-t1-c1', 'Capitulo 1')])

    serie = described_class.new('Dark', 'ser-001', '2017', 'Misterio', [temporada])

    expect(serie.titulo).to eq 'Dark'
    expect(serie.identificador).to eq 'ser-001'
    expect(serie.anio).to eq 2017
    expect(serie.genero).to eq 'Misterio'
    expect(serie.temporadas).to eq [temporada]
  end

  it 'deberia saber cuantos capitulos tiene en total' do
    primera = Temporada.new(1, [Capitulo.new('ser-001-t1-c1', 'Capitulo 1'),
                                Capitulo.new('ser-001-t1-c2', 'Capitulo 2')])
    segunda = Temporada.new(2, [Capitulo.new('ser-001-t2-c1', 'Capitulo 1')])

    serie = described_class.new('Dark', 'ser-001', '2017', 'Misterio', [primera, segunda])

    expect(serie.cantidad_de_capitulos).to eq 3
  end

  it 'su novedad es de la fecha en que se cargo' do
    temporada = Temporada.new(1, [Capitulo.new('ser-001-t1-c1', 'Capitulo 1')])
    serie = described_class.new('Dark', 'ser-001', '2017', 'Misterio', [temporada])
    serie.created_on = Date.new(2026, 10, 20)

    expect(serie.fecha_de_novedad).to eq Date.new(2026, 10, 20)
  end

  it 'su novedad es la del capitulo mas nuevo cuando se le agrego uno despues' do
    viejo = Capitulo.new('ser-001-t1-c1', 'Capitulo 1')
    viejo.created_on = Date.new(2026, 10, 20)
    nuevo = Capitulo.new('ser-001-t1-c2', 'Capitulo 2')
    nuevo.created_on = Date.new(2026, 11, 13)
    serie = described_class.new('Dark', 'ser-001', '2017', 'Misterio',
                                [Temporada.new(1, [viejo, nuevo])])
    serie.created_on = Date.new(2026, 10, 20)

    expect(serie.fecha_de_novedad).to eq Date.new(2026, 11, 13)
  end

  it 'deberia agregar un capitulo a una de sus temporadas' do
    primero = Capitulo.new('ser-001-t1-c1', 'Capitulo 1')
    segundo = Capitulo.new('ser-001-t1-c2', 'Capitulo 2')
    serie = described_class.new('Dark', 'ser-001', '2017', 'Misterio',
                                [Temporada.new(1, [primero])])

    serie.agregar_capitulo_en_temporada(1, segundo)

    expect(serie.temporadas.first.capitulos).to eq [primero, segundo]
  end

  it 'deberia crear la temporada al agregar un capitulo en una temporada inexistente' do
    primero = Capitulo.new('ser-001-t1-c1', 'Secretos')
    nuevo = Capitulo.new('ser-001-t2-c1', 'Comienzos')
    serie = described_class.new('Dark', 'ser-001', '2017', 'Misterio',
                                [Temporada.new(1, [primero])])

    serie.agregar_capitulo_en_temporada(2, nuevo)

    expect(serie.temporadas.map(&:numero)).to eq [1, 2]
    expect(serie.temporadas.last.capitulos).to eq [nuevo]
  end

  it 'deberia construirse desde sus datos con sus temporadas y capitulos' do
    datos_de_capitulos = [DatosDeCapitulo.new('ser-001-t1-c1', 'Secretos')]
    datos_de_temporadas = [DatosDeTemporada.new(1, datos_de_capitulos)]
    datos = DatosDeSerie.new('Dark', 'ser-001', '2017', 'Misterio', datos_de_temporadas)

    serie = described_class.desde_datos(datos)

    expect(serie.titulo).to eq 'Dark'
    expect(serie.identificador).to eq 'ser-001'
    expect(serie.anio).to eq 2017
    expect(serie.genero).to eq 'Misterio'
    expect(serie.temporadas.first.numero).to eq 1
    expect(serie.temporadas.first.capitulos.map(&:identificador)).to eq ['ser-001-t1-c1']
  end

  describe 'clasificacion' do
    def temporada_con(numero, cantidad_de_capitulos)
      capitulos = (1..cantidad_de_capitulos).map do |orden|
        Capitulo.new("ser-003-t#{numero}-c#{orden}", "Capitulo #{orden}")
      end
      Temporada.new(numero, capitulos)
    end

    it 'deberia ser miniserie si tiene una temporada con ocho capitulos' do
      serie = described_class.new('Dark', 'ser-003', '2017', 'Misterio', [temporada_con(1, 8)])

      expect(serie.miniserie?).to be true
    end

    it 'no deberia ser miniserie si tiene una temporada con nueve capitulos' do
      serie = described_class.new('Dark', 'ser-003', '2017', 'Misterio', [temporada_con(1, 9)])

      expect(serie.miniserie?).to be false
    end

    it 'no deberia ser miniserie si tiene mas de una temporada' do
      primera = Temporada.new(1, [Capitulo.new('ser-001-t1-c1', 'Capitulo 1')])
      segunda = Temporada.new(2, [Capitulo.new('ser-001-t2-c1', 'Capitulo 1')])
      serie = described_class.new('Dark', 'ser-001', '2017', 'Misterio', [primera, segunda])

      expect(serie.miniserie?).to be false
    end

    it 'deberia tener tipo miniserie si es una miniserie' do
      serie = described_class.new('Dark', 'ser-003', '2017', 'Misterio', [temporada_con(1, 8)])

      expect(serie.tipo).to eq :miniserie
    end

    it 'deberia tener tipo serie si no es una miniserie' do
      serie = described_class.new('Dark', 'ser-003', '2017', 'Misterio', [temporada_con(1, 9)])

      expect(serie.tipo).to eq :serie
    end
  end

  describe 'validaciones de campos' do
    it 'no permite crear una serie sin titulo' do
      expect { described_class.new(nil, 'ser-001', '2017', 'Misterio', []) }
        .to raise_error(CamposFaltantes)
    end
  end

  describe 'validaciones de temporadas' do
    it 'no permite crear una serie con numeros de temporada repetidos' do
      primera = Temporada.new(1, [Capitulo.new('ser-009-t1-c1', 'Capitulo 1')])
      otra = Temporada.new(1, [Capitulo.new('ser-009-t1-c2', 'Capitulo 2')])

      expect { described_class.new('Dark', 'ser-009', '2017', 'Misterio', [primera, otra]) }
        .to raise_error(TemporadaRepetida)
    end
  end

  describe 'validaciones de capitulos' do
    it 'no permite agregar un capitulo con un identificador que ya tiene la serie' do
      serie = described_class.new('Dark', 'ser-012', '2017', 'Misterio',
                                  [Temporada.new(1, [Capitulo.new('cap-012-01', 'Capitulo 1')])])

      expect { serie.agregar_capitulo_en_temporada(1, Capitulo.new('cap-012-01', 'Otro capitulo')) }
        .to raise_error(CapituloRepetido)
    end

    it 'no permite crear una serie con identificadores de capitulo repetidos en una temporada' do
      capitulos = [Capitulo.new('cap-008-01', 'Capitulo 1'),
                   Capitulo.new('cap-008-01', 'Capitulo 2')]
      temporada = Temporada.new(1, capitulos)

      expect { described_class.new('Dark', 'ser-008', '2017', 'Misterio', [temporada]) }
        .to raise_error(CapituloRepetido)
    end
  end

  describe 'como contenido de los likes' do
    let(:capitulo) { Capitulo.new('ser-001-t1-c1', 'Capitulo 1') }
    let(:dark) do
      described_class.new('Dark', 'ser-001', '2017', 'Misterio', [Temporada.new(1, [capitulo])])
    end

    it 'incluye a sus capitulos y no a otros' do
      expect(dark.incluye?(capitulo)).to be true
      expect(dark.incluye?(Capitulo.new('ser-002-t1-c1', 'Otro'))).to be false
    end

    it 'le pide a las calificaciones que decidan como serie' do
      calificaciones = double('calificaciones')
      allow(calificaciones).to receive(:alcanzan_serie?).with(dark).and_return(false)

      expect(dark.alcanzado_por?(calificaciones)).to be false
    end

    it 'lo que se ve de una serie son sus capitulos' do
      expect(dark.visualizables).to eq [capitulo]
    end
  end

  describe 'su detalle' do
    let(:dark) do
      capitulos = (1..10).map { |orden| Capitulo.new("cap-#{orden}", "Capitulo #{orden}") }
      Serie.new('Dark', 'ser-001', '2017', 'Misterio', [Temporada.new(1, capitulos)])
    end

    it 'lleva el director, el idioma original, las temporadas y los episodios' do
      informacion = InformacionDeOmdb.new('Baran bo Odar', 'Alemán', '60 min', 3, 26)

      detalle = dark.detalle_con(informacion)

      expect(detalle.datos.map(&:nombre)).to eq %w[director idioma_original temporadas episodios]
      expect(detalle.datos.map(&:valor)).to eq ['Baran bo Odar', 'Alemán', 3, 26]
    end

    it 'de una miniserie lleva los mismos datos' do
      capitulos = (1..7).map { |orden| Capitulo.new("cap-#{orden}", "Capitulo #{orden}") }
      gambito = Serie.new('Gambito de dama', 'ser-002', '2020', 'Drama',
                          [Temporada.new(1, capitulos)])

      detalle = gambito.detalle_con(InformacionDeOmdb.new('Scott Frank', 'Inglés', nil, 1, 7))

      expect(detalle.tipo).to eq :miniserie
      expect(detalle.datos.map(&:nombre)).to eq %w[director idioma_original temporadas episodios]
    end
  end
end
