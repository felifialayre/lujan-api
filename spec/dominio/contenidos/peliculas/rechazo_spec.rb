require 'spec_helper'
require_relative '../../../../dominio/contenidos/peliculas/rechazo'

describe Rechazo do
  it 'deberia conservar el identificador de la pelicula rechazada' do
    rechazo = described_class.new(0, 'nf-0001', 'campos_faltantes')

    expect(rechazo.posicion).to eq 0
    expect(rechazo.identificador).to eq 'nf-0001'
    expect(rechazo.motivo).to eq 'campos_faltantes'
  end

  it 'deberia avisar cuando la pelicula no trae identificador' do
    rechazo = described_class.new(0, nil, 'campos_faltantes')

    expect(rechazo.identificador).to eq Rechazo::SIN_IDENTIFICADOR
  end

  it 'deberia avisar cuando el identificador viene vacio' do
    rechazo = described_class.new(0, '   ', 'campos_faltantes')

    expect(rechazo.identificador).to eq Rechazo::SIN_IDENTIFICADOR
  end
end
