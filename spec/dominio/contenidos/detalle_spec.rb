require 'spec_helper'
require_relative '../../../dominio/contenidos/detalle'
require_relative '../../../dominio/contenidos/peliculas/pelicula'

describe Detalle do
  it 'deberia exponer el identificador, titulo, tipo y genero de su contenido' do
    pelicula = Pelicula.new('Matrix', 'matrix', 1999, 'Ciencia ficción')

    detalle = described_class.new(pelicula, [])

    expect(detalle.identificador).to eq 'matrix'
    expect(detalle.titulo).to eq 'Matrix'
    expect(detalle.tipo).to eq :pelicula
    expect(detalle.genero).to eq 'Ciencia ficción'
  end
end
