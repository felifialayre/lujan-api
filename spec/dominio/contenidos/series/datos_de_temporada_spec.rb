require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/datos_de_capitulo'
require_relative '../../../../dominio/contenidos/series/datos_de_temporada'

describe DatosDeTemporada do
  it 'deberia exponer numero y datos de capitulos' do
    datos_de_capitulos = [DatosDeCapitulo.new('cap-001', 'Capitulo 1')]

    datos = described_class.new(1, datos_de_capitulos)

    expect(datos.numero).to eq 1
    expect(datos.datos_de_capitulos).to eq datos_de_capitulos
  end

  it 'deberia construirse desde el hash del request con sus capitulos' do
    hash = { numero: 1,
             capitulos: [{ identificador: 'cap-001', titulo: 'Secretos' },
                         { identificador: 'cap-002', titulo: 'Mentiras' }] }

    datos = described_class.desde_hash(hash)

    expect(datos.numero).to eq 1
    expect(datos.datos_de_capitulos.map(&:identificador)).to eq %w[cap-001 cap-002]
  end
end
