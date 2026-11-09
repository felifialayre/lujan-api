require 'integration_helper'
require_relative '../../dominio/pelicula'
require_relative '../../persistencia/repositorio_peliculas'

describe 'RepositorioPeliculas', :integration do
  it 'deberia guardar una pelicula asignandole un id y recuperarla con sus datos' do
    repositorio = RepositorioPeliculas.new
    pelicula = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')

    repositorio.save(pelicula)

    expect(pelicula.id).not_to be_nil

    recuperada = repositorio.find(pelicula.id)
    expect(recuperada.titulo).to eq 'Matrix'
    expect(recuperada.identificador).to eq 'nf-0001'
    expect(recuperada.anio).to eq 1999
    expect(recuperada.genero).to eq 'Ciencia ficción'
  end
end
