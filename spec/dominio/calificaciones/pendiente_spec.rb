require 'spec_helper'
require_relative '../../../dominio/calificaciones/pendiente'

describe Pendiente do
  it 'no esta respondida y no tiene puntaje' do
    calificacion = described_class.new

    expect(calificacion.respondida?).to be false
    expect(calificacion.puntaje).to be_nil
    expect(calificacion.nombre).to eq 'pendiente'
  end
end
