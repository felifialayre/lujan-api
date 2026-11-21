require 'spec_helper'
require_relative '../../../dominio/contenidos/dato_del_detalle'

describe DatoDelDetalle do
  it 'deberia exponer su nombre y su valor' do
    dato = described_class.new(:director, 'Lana Wachowski')

    expect(dato.nombre).to eq :director
    expect(dato.valor).to eq 'Lana Wachowski'
  end
end
