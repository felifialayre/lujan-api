require 'spec_helper'
require_relative '../../../dominio/contenidos/proveedor_de_detalles'

describe ProveedorDeDetalles do
  it 'obliga a las subclases a informar lo que saben de un titulo' do
    expect { described_class.new.informacion_de('Matrix') }.to raise_error 'Subclass must implement'
  end
end
