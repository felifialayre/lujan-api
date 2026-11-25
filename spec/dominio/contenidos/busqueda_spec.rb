require 'spec_helper'
require_relative '../../../dominio/contenidos/busqueda'
require_relative '../../../dominio/contenidos/peliculas/pelicula'

describe Busqueda do
  it 'deberia encontrar el contenido cuyo titulo coincide' do
    matrix = Pelicula.new('Matrix', 'matrix', 1999, 'Ciencia ficción')

    busqueda = described_class.new('Matrix')

    expect(busqueda.encuentra?(matrix)).to be true
  end
end
