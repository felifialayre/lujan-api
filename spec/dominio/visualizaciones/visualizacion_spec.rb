require 'spec_helper'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/pelicula'

describe Visualizacion do
  it 'deberia exponer el usuario y la pelicula visualizada' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    expect(visualizacion.usuario).to eq usuario
    expect(visualizacion.pelicula).to eq pelicula
  end
end
