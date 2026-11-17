require 'spec_helper'
require_relative '../../../dominio/calificaciones/calificacion'

describe Calificacion do
  it 'obliga a las subclases a implementar su nombre' do
    expect { described_class.new.nombre }.to raise_error 'Subclass must implement'
  end

  it 'obliga a las subclases a implementar si fue respondida' do
    expect { described_class.new.respondida? }.to raise_error 'Subclass must implement'
  end
end
