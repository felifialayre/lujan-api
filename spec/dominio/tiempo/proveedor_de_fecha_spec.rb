require 'spec_helper'
require_relative '../../../dominio/tiempo/proveedor_de_fecha'

describe ProveedorDeFecha do
  it 'obliga a las subclases a informar que dia es hoy' do
    expect { described_class.new.hoy }.to raise_error 'Subclass must implement'
  end
end
