require 'spec_helper'
require 'date'
require_relative '../../conectores/proveedor_de_fecha_del_sistema'

describe ProveedorDeFechaDelSistema do
  it 'informa una fecha del calendario' do
    expect(described_class.new.hoy).to be_a Date
  end
end
