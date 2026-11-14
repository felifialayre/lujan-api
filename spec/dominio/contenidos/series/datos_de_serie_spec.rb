require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/datos_de_capitulo'
require_relative '../../../../dominio/contenidos/series/datos_de_temporada'
require_relative '../../../../dominio/contenidos/series/datos_de_serie'

describe DatosDeSerie do
  it 'deberia exponer los datos de la serie y sus temporadas' do
    datos_de_capitulos = [DatosDeCapitulo.new('cap-001', 'Capitulo 1')]
    datos_de_temporadas = [DatosDeTemporada.new(1, datos_de_capitulos)]

    datos = described_class.new('Dark', 'ser-001', '2017', 'Misterio', datos_de_temporadas)

    expect(datos.titulo).to eq 'Dark'
    expect(datos.identificador).to eq 'ser-001'
    expect(datos.anio).to eq '2017'
    expect(datos.genero).to eq 'Misterio'
    expect(datos.datos_de_temporadas).to eq datos_de_temporadas
  end

  it 'deberia construirse desde el hash del request con sus temporadas' do
    hash = { titulo: 'Dark', identificador: 'ser-001', anio: '2017', genero: 'Misterio',
             temporadas: [{ numero: 1,
                            capitulos: [{ identificador: 'cap-001', titulo: 'Secretos' }] }] }

    datos = described_class.desde_hash(hash)

    expect(datos.titulo).to eq 'Dark'
    expect(datos.identificador).to eq 'ser-001'
    expect(datos.anio).to eq '2017'
    expect(datos.genero).to eq 'Misterio'
    expect(datos.datos_de_temporadas.first.numero).to eq 1
    expect(datos.datos_de_temporadas.first.datos_de_capitulos.first.identificador).to eq 'cap-001'
  end
end
