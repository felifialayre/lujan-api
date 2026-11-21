require 'spec_helper'
require_relative '../../../dominio/contenidos/dato_del_detalle'

describe DatoDelDetalle do
  it 'deberia exponer su nombre y su valor' do
    dato = described_class.new('director', 'Lana Wachowski')

    expect(dato.nombre).to eq 'director'
    expect(dato.valor).to eq 'Lana Wachowski'
  end

  it 'deberia rechazar un valor vacio' do
    expect { described_class.new('director', '') }.to raise_error ArgumentError
  end

  it 'deberia rechazar un valor nulo' do
    expect { described_class.new('director', nil) }.to raise_error ArgumentError
  end

  it 'deberia no existir cuando el valor no esta' do
    expect(described_class.posible('director', 'Lana Wachowski')).not_to be_nil
    expect(described_class.posible('director', '')).to be_nil
    expect(described_class.posible('director', nil)).to be_nil
  end

  it 'deberia no existir cuando OMDB avisa que no tiene el dato' do
    expect(described_class.posible('director', 'N/A')).to be_nil
  end
end
