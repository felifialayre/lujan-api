require 'spec_helper'
require_relative '../../../dominio/calificaciones/puntaje'

describe Puntaje do
  it 'deberia conocer su valor' do
    expect(described_class.new(4).valor).to eq 4
  end

  it 'deberia mostrarse como el texto de su valor' do
    expect(described_class.new(4).etiqueta).to eq '4'
  end

  it 'deberia rechazar un valor mayor al maximo y menor al mínimo' do
    expect { described_class.new(6) }.to raise_error(ErrorDeCalificacion)
    expect { described_class.new(0) }.to raise_error(ErrorDeCalificacion)
  end

  it 'deberia rechazar un valor que no es un numero' do
    expect { described_class.new('milanesa') }.to raise_error(ErrorDeCalificacion)
  end

  it 'deberia conocer los puntajes posibles, de menor a mayor' do
    expect(described_class.posibles.map(&:valor)).to eq [1, 2, 3, 4, 5]
  end
end
