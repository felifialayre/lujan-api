require 'spec_helper'
require_relative '../../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../../dominio/errores'
require_relative '../../../../dominio/contenidos/informacion_de_omdb'

describe Pelicula do
  let(:identificador) { 'e8d97071-ccec-40dc-bfa4-480f1ff751a5' }

  it 'deberia ser un contenido visualizable' do
    expect(described_class.new('Matrix', identificador, 1999, 'Ciencia ficción'))
      .to be_a ContenidoVisualizable
  end

  it 'expone el titulo, el identificador, el anio y el genero' do
    pelicula = described_class.new('Matrix', identificador, 1999, 'Ciencia ficción')

    expect(pelicula.titulo).to eq 'Matrix'
    expect(pelicula.identificador).to eq identificador
    expect(pelicula.anio).to eq 1999
    expect(pelicula.genero).to eq 'Ciencia ficción'
  end

  it 'deberia informar que es una pelicula' do
    pelicula = described_class.new('Matrix', identificador, 1999, 'Ciencia ficción')

    expect(pelicula.tipo).to eq :pelicula
  end

  it 'su novedad es de la fecha en que se cargo' do
    pelicula = described_class.new('Matrix', identificador, 1999, 'Ciencia ficción')
    pelicula.created_on = Date.new(2026, 11, 12)

    expect(pelicula.fecha_de_novedad).to eq Date.new(2026, 11, 12)
  end

  describe 'validaciones de anio' do
    it 'no permite crear una pelicula con un anio menor a 1800' do
      expect { described_class.new('Matrix', 'nf-0001', 1799, 'Ciencia ficción') }
        .to raise_error(ContenidoInvalido)
    end

    it 'no permite crear una pelicula con un anio mayor al actual' do
      anio_futuro = Time.now.year + 1

      expect { described_class.new('Matrix', 'nf-0001', anio_futuro, 'Ciencia ficción') }
        .to raise_error(AnioInvalido)
    end

    it 'no permite crear una pelicula con un anio no numerico' do
      expect { described_class.new('Matrix', 'nf-0001', 'mil novecientos', 'Ciencia ficción') }
        .to raise_error(AnioInvalido)
    end
  end

  describe 'validaciones de campos' do
    it 'no permite crear una pelicula sin titulo' do
      expect { described_class.new(nil, 'nf-0001', 1999, 'Ciencia ficción') }
        .to raise_error(CamposFaltantes)
    end

    it 'no permite crear una pelicula sin anio' do
      expect { described_class.new('Matrix', 'nf-0001', nil, 'Ciencia ficción') }
        .to raise_error(CamposFaltantes)
    end

    it 'considera faltante un campo que llega vacio' do
      expect { described_class.new('   ', 'nf-0001', 1999, 'Ciencia ficción') }
        .to raise_error(CamposFaltantes)
    end

    it 'informa campos_faltantes como motivo del rechazo' do
      expect { described_class.new('Matrix', 'nf-0001', 1999, nil) }
        .to raise_error(CamposFaltantes) { |error| expect(error.motivo).to eq 'campos_faltantes' }
    end
  end

  describe 'como contenido de los likes' do
    let(:matrix) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }

    it 'se incluye a si misma' do
      expect(matrix.incluye?(Pelicula.new('Matrix', 'pel-001', 1999, 'Drama'))).to be true
      expect(matrix.incluye?(Pelicula.new('Alien', 'pel-002', 1979, 'Terror'))).to be false
    end

    it 'le pide a las calificaciones que decidan como pelicula' do
      calificaciones = double('calificaciones')
      allow(calificaciones).to receive(:alcanzan_pelicula?).with(matrix).and_return(true)

      expect(matrix.alcanzado_por?(calificaciones)).to be true
    end

    it 'su unico visualizable es ella misma' do
      expect(matrix.visualizables).to eq [matrix]
    end
  end

  describe 'su detalle' do
    let(:matrix) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }

    it 'lleva el director, el idioma original y la duracion' do
      informacion = InformacionDeOmdb.new('Lana Wachowski', 'Inglés', '136 min', 3, 26)

      detalle = matrix.detalle_con(informacion)

      expect(detalle.datos.map(&:nombre)).to eq %w[director idioma_original duracion]
      expect(detalle.datos.map(&:valor)).to eq ['Lana Wachowski', 'Inglés', '136 min']
    end

    it 'no lleva los datos que OMDB no tiene' do
      informacion = InformacionDeOmdb.new('Lana Wachowski', 'N/A', nil, nil, nil)

      detalle = matrix.detalle_con(informacion)

      expect(detalle.datos.map(&:nombre)).to eq ['director']
    end

    it 'no lleva ningun dato cuando no hay informacion de OMDB' do
      detalle = matrix.detalle_con(InformacionDeOmdb.vacia)

      expect(detalle.datos).to be_empty
      expect(detalle.titulo).to eq 'Matrix'
    end
  end
end
