require 'integration_helper'
require_relative '../../dominio/pelicula'
require_relative '../../persistencia/repositorio_peliculas'

describe 'RepositorioPeliculas', :integration do
  it 'guardar una pelicula asignandole un id y recuperarla con sus datos' do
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

  it 'buscar una pelicula por su identificador' do
    repositorio = RepositorioPeliculas.new
    repositorio.save(Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción'))

    encontrada = repositorio.buscar_con_identificador('nf-0001')

    expect(encontrada.titulo).to eq 'Matrix'
    expect(encontrada.identificador).to eq 'nf-0001'
  end
end
