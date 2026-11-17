require 'spec_helper'
require_relative '../../../dominio/calificaciones/descartada'

describe Descartada do
  it 'esta respondida y no tiene puntaje' do
    calificacion = described_class.new

    expect(calificacion.respondida?).to be true
    expect(calificacion.puntaje).to be_nil
    expect(calificacion.nombre).to eq 'descartada'
  end
end
