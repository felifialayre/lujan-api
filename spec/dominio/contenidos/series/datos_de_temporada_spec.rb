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
end
