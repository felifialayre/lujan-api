require 'spec_helper'
require_relative '../../dominio/pelicula'

describe Pelicula do
  let(:identificador) { 'e8d97071-ccec-40dc-bfa4-480f1ff751a5' }

  it 'expone el titulo, el identificador, el anio y el genero' do
    pelicula = described_class.new('Matrix', identificador, 1999, 'Ciencia ficción')

    expect(pelicula.titulo).to eq 'Matrix'
    expect(pelicula.identificador).to eq identificador
    expect(pelicula.anio).to eq 1999
    expect(pelicula.genero).to eq 'Ciencia ficción'
  end
end
