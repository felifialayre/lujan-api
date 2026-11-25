require 'spec_helper'
require_relative '../../conectores/datos_de_capitulo'
require_relative '../../conectores/datos_de_miniserie'

describe DatosDeMiniserie do
  it 'deberia exponer los datos de la miniserie y sus capitulos' do
    datos_de_capitulos = [DatosDeCapitulo.new('min-001-c1', 'Aperturas')]

    datos = described_class.new('Gambito de dama', 'min-001', '2020', 'Drama', datos_de_capitulos)

    expect(datos.titulo).to eq 'Gambito de dama'
    expect(datos.identificador).to eq 'min-001'
    expect(datos.anio).to eq '2020'
    expect(datos.genero).to eq 'Drama'
    expect(datos.datos_de_capitulos).to eq datos_de_capitulos
  end

  it 'deberia construirse desde el hash del request con sus capitulos' do
    hash = { titulo: 'Gambito de dama', identificador: 'min-001', anio: '2020', genero: 'Drama',
             capitulos: [{ id_visualizable: 'min-001-c1', titulo: 'Aperturas' }] }

    datos = described_class.desde_hash(hash)

    expect(datos.titulo).to eq 'Gambito de dama'
    expect(datos.identificador).to eq 'min-001'
    expect(datos.anio).to eq '2020'
    expect(datos.genero).to eq 'Drama'
    expect(datos.datos_de_capitulos.first.identificador).to eq 'min-001-c1'
    expect(datos.datos_de_capitulos.first.titulo).to eq 'Aperturas'
  end

  it 'deberia quedarse sin capitulos si el request no los trae' do
    hash = { titulo: 'Gambito de dama', identificador: 'min-001', anio: '2020', genero: 'Drama' }

    datos = described_class.desde_hash(hash)

    expect(datos.datos_de_capitulos).to eq []
  end
end
