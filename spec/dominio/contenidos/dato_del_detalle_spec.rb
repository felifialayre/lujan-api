require 'spec_helper'
require_relative '../../../dominio/contenidos/dato_del_detalle'

describe DatoDelDetalle do
  it 'deberia exponer su nombre y su valor' do
    dato = described_class.new(:director, 'Lana Wachowski')

    expect(dato.nombre).to eq :director
    expect(dato.valor).to eq 'Lana Wachowski'
  end

  it 'deberia rechazar un valor vacio' do
    expect { described_class.new(:director, '') }.to raise_error ArgumentError
  end

  it 'deberia rechazar un valor nulo' do
    expect { described_class.new(:director, nil) }.to raise_error ArgumentError
  end
end
