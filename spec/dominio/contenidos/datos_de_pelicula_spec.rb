require 'spec_helper'
require_relative '../../../dominio/contenidos/datos_de_pelicula'

describe DatosDePelicula do
  it 'deberia construirse desde un hash' do
    datos = described_class.desde_hash({ titulo: 'Matrix', identificador: 'nf-0001',
                                         anio: 1999, genero: 'Ciencia ficción' })

    expect(datos.titulo).to eq 'Matrix'
    expect(datos.identificador).to eq 'nf-0001'
    expect(datos.anio).to eq 1999
    expect(datos.genero).to eq 'Ciencia ficción'
  end

  it 'deberia dejar en nil el campo que el hash no trae' do
    datos = described_class.desde_hash({ identificador: 'nf-0001', anio: 1999,
                                         genero: 'Ciencia ficción' })

    expect(datos.titulo).to be_nil
    expect(datos.identificador).to eq 'nf-0001'
  end
end
