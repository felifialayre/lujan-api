require 'spec_helper'
require_relative '../../../dominio/calificaciones/calificada'

describe Calificada do
  it 'esta respondida y conserva su puntaje' do
    calificacion = described_class.new(4)

    expect(calificacion.respondida?).to be true
    expect(calificacion.puntaje).to eq 4
    expect(calificacion.nombre).to eq 'calificada'
  end

  it 'no puede construirse con un puntaje fuera del rango' do
    expect { described_class.new(0) }.to raise_error ErrorDeCalificacion
    expect { described_class.new(6) }.to raise_error ErrorDeCalificacion
    expect { described_class.new('banana') }.to raise_error ErrorDeCalificacion
  end
end
