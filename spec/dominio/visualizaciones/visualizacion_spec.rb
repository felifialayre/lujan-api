require 'spec_helper'
require_relative '../../../dominio/visualizaciones/visualizacion'

describe Visualizacion do
  it 'deberia exponer el usuario y la pelicula visualizada' do
    visualizacion = described_class.new(1, 2)

    expect(visualizacion.usuario_id).to eq 1
    expect(visualizacion.pelicula_id).to eq 2
  end
end
