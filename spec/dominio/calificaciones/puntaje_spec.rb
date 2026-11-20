require 'spec_helper'
require_relative '../../../dominio/calificaciones/puntaje'

describe Puntaje do
  it 'deberia conocer su valor' do
    expect(described_class.new(4).valor).to eq 4
  end

  it 'deberia mostrarse como el texto de su valor' do
    expect(described_class.new(4).etiqueta).to eq '4'
  end
end
