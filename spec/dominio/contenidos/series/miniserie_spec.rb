require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/miniserie'
require_relative '../../../../dominio/contenidos/series/capitulo'
require_relative '../../../../conectores/datos_de_miniserie'
require_relative '../../../../conectores/datos_de_capitulo'
require_relative '../../../../dominio/errores'
require_relative '../../../../dominio/contenidos/informacion_de_omdb'

describe Miniserie do
  def capitulos(cantidad)
    (1..cantidad).map { |orden| Capitulo.new("min-001-c#{orden}", "Capitulo #{orden}") }
  end

  it 'deberia armar una sola temporada con los capitulos que recibe' do
    capitulo = Capitulo.new('min-001-c1', 'Aperturas')

    miniserie = described_class.new('Gambito de dama', 'min-001', '2020', 'Drama', [capitulo])

    expect(miniserie.temporadas.size).to eq 1
    expect(miniserie.capitulos).to eq [capitulo]
  end

  it 'deberia construirse desde sus datos con sus capitulos en una sola temporada' do
    datos_de_capitulos = [DatosDeCapitulo.new('min-001-c1', 'Aperturas')]
    datos = DatosDeMiniserie.new('Gambito de dama', 'min-001', '2020', 'Drama', datos_de_capitulos)

    miniserie = described_class.desde_datos(datos)

    expect(miniserie.identificador).to eq 'min-001'
    expect(miniserie.temporadas.size).to eq 1
    expect(miniserie.capitulos.first.identificador).to eq 'min-001-c1'
  end

  it 'no deberia dejarse construir con mas de ocho capitulos' do
    expect { described_class.new('Contenido', 'min-003', '2020', 'Drama', capitulos(9)) }
      .to raise_error LimiteDeMiniserieSuperado
  end

  it 'deberia agregar un capitulo a su unica temporada' do
    miniserie = described_class.new('Chernobyl', 'min-002', '2019', 'Drama', capitulos(7))
    nuevo = Capitulo.new('min-002-c8', 'Vichnaya Pamyat')

    miniserie.agregar_capitulo(nuevo)

    expect(miniserie.cantidad_de_capitulos).to eq 8
    expect(miniserie.temporadas.size).to eq 1
  end

  it 'no deberia agregar un capitulo que la haria superar el limite' do
    miniserie = described_class.new('Chernobyl', 'min-002', '2019', 'Drama', capitulos(8))
    nuevo = Capitulo.new('min-002-c9', 'Un capitulo de mas')

    expect { miniserie.agregar_capitulo(nuevo) }.to raise_error LimiteDeMiniserieSuperado
    expect(miniserie.cantidad_de_capitulos).to eq 8
  end

  it 'deberia tener tipo miniserie' do
    miniserie = described_class.new('Gambito de dama', 'min-001', '2020', 'Drama', capitulos(1))

    expect(miniserie.tipo).to eq :miniserie
  end

  it 'su detalle lleva los mismos datos que el de una serie' do
    miniserie = described_class.new('Gambito de dama', 'min-001', '2020', 'Drama', capitulos(7))

    detalle = miniserie.detalle_con(InformacionDeOmdb.new('Scott Frank', 'Inglés', nil, 1, 7))

    expect(detalle.tipo).to eq :miniserie
    expect(detalle.datos.map(&:nombre)).to eq %w[director idioma_original temporadas episodios]
  end

  it 'deberia saber que es una miniserie' do
    miniserie = described_class.new('Gambito de dama', 'min-001', '2020', 'Drama', capitulos(1))

    expect(miniserie.miniserie?).to be true
  end
end
