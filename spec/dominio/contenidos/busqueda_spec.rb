require 'spec_helper'
require_relative '../../../dominio/contenidos/busqueda'
require_relative '../../../dominio/contenidos/peliculas/pelicula'

describe Busqueda do
  it 'deberia encontrar el contenido cuyo titulo coincide' do
    matrix = Pelicula.new('Matrix', 'matrix', 1999, 'Ciencia ficción')

    busqueda = described_class.new('Matrix')

    expect(busqueda.encuentra?(matrix)).to be true
  end

  it 'deberia no encontrar un contenido con otro titulo' do
    matrix = Pelicula.new('Matrix', 'matrix', 1999, 'Ciencia ficción')

    busqueda = described_class.new('Alien')

    expect(busqueda.encuentra?(matrix)).to be false
  end

  it 'deberia encontrar el contenido sin distinguir mayusculas' do
    matrix = Pelicula.new('Matrix', 'matrix', 1999, 'Ciencia ficción')

    expect(described_class.new('matrix').encuentra?(matrix)).to be true
    expect(described_class.new('MATRIX').encuentra?(matrix)).to be true
  end

  it 'deberia encontrar el contenido sin distinguir tildes' do
    matrix = Pelicula.new('Matrix', 'matrix', 1999, 'Ciencia ficción')
    amelie = Pelicula.new('Amélie', 'amelie', 2001, 'Comedia')

    expect(described_class.new('Mátrix').encuentra?(matrix)).to be true
    expect(described_class.new('Amelie').encuentra?(amelie)).to be true
  end

  it 'deberia encontrar el contenido con una parte de su titulo' do
    matrix = Pelicula.new('Matrix Reloaded', 'matrix-reloaded', 2003, 'Ciencia ficción')

    busqueda = described_class.new('matr')

    expect(busqueda.encuentra?(matrix)).to be true
  end

  it 'deberia rechazar una busqueda sin titulo' do
    expect { described_class.new('') }.to raise_error TituloDeBusquedaFaltante
    expect { described_class.new(nil) }.to raise_error TituloDeBusquedaFaltante
  end
end
