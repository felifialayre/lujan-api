require 'spec_helper'
require_relative '../../../dominio/contenidos/contenido_visualizable'

describe ContenidoVisualizable do
  let(:contenido) { described_class.new }

  it 'obliga a las subclases a implementar el identificador' do
    expect { contenido.identificador }.to raise_error 'Subclass must implement'
  end

  it 'obliga a las subclases a implementar el titulo' do
    expect { contenido.titulo }.to raise_error 'Subclass must implement'
  end
end
