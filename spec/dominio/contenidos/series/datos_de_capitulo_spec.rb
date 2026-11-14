require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/datos_de_capitulo'

describe DatosDeCapitulo do
  it 'deberia exponer identificador y titulo' do
    datos = described_class.new('cap-001', 'Capitulo 1')

    expect(datos.identificador).to eq 'cap-001'
    expect(datos.titulo).to eq 'Capitulo 1'
  end

  it 'deberia construirse desde el hash del request' do
    datos = described_class.desde_hash({ identificador: 'cap-001', titulo: 'Secretos' })

    expect(datos.identificador).to eq 'cap-001'
    expect(datos.titulo).to eq 'Secretos'
  end
end
