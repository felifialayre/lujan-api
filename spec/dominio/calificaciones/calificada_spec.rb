require 'spec_helper'
require 'date'
require_relative '../../../dominio/calificaciones/calificada'

describe Calificada do
  let(:hoy) { Date.new(2026, 11, 17) }

  it 'esta respondida y conserva su puntaje' do
    calificacion = described_class.new(4, hoy)

    expect(calificacion.respondida?).to be true
    expect(calificacion.puntaje).to eq 4
    expect(calificacion.nombre).to eq 'calificada'
  end

  it 'no puede construirse con un puntaje fuera del rango' do
    expect { described_class.new(0, hoy) }.to raise_error ErrorDeCalificacion
    expect { described_class.new(6, hoy) }.to raise_error ErrorDeCalificacion
    expect { described_class.new('banana', hoy) }.to raise_error ErrorDeCalificacion
  end
end
