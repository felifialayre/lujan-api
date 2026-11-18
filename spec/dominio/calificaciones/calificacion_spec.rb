require 'spec_helper'
require 'date'
require_relative '../../../dominio/calificaciones/calificacion'
require_relative '../../../dominio/calificaciones/pendiente'
require_relative '../../../dominio/calificaciones/calificada'
require_relative '../../../dominio/calificaciones/descartada'

describe Calificacion do
  let(:hoy) { Date.new(2026, 11, 17) }

  it 'obliga a las subclases a implementar su nombre' do
    expect { described_class.new.nombre }.to raise_error 'Subclass must implement'
  end

  it 'obliga a las subclases a implementar si fue respondida' do
    expect { described_class.new.respondida? }.to raise_error 'Subclass must implement'
  end

  it 'deberia interpretar la respuesta de no calificar como descartada' do
    expect(described_class.desde_respuesta(Calificacion::SIN_CALIFICAR, hoy)).to be_a Descartada
  end

  it 'deberia interpretar un puntaje como calificada' do
    calificacion = described_class.desde_respuesta(4, hoy)

    expect(calificacion).to be_a Calificada
    expect(calificacion.puntaje).to eq 4
  end

  it 'deberia reconstruir cada calificacion desde lo persistido' do
    expect(described_class.desde(Calificacion::PENDIENTE, nil, nil)).to be_a Pendiente
    expect(described_class.desde(Calificacion::DESCARTADA, nil, nil)).to be_a Descartada
    expect(described_class.desde(Calificacion::CALIFICADA, 5, hoy).puntaje).to eq 5
  end
end
