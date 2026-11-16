require 'spec_helper'
require_relative '../../../../dominio/contenidos/peliculas/peliculas'
require_relative '../../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../../persistencia/repositorio_peliculas'

describe Peliculas do
  let(:repositorio) { instance_double(RepositorioPeliculas) }
  let(:peliculas) { described_class.new(repositorio) }
  let(:matrix) { Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción') }
  let(:alien) { Pelicula.new('Alien', 'nf-0002', 1979, 'Terror') }

  it 'deberia guardar todas las peliculas que le pasan' do
    allow(repositorio).to receive(:save)

    peliculas.guardar_todas([matrix, alien])

    expect(repositorio).to have_received(:save).with(matrix)
    expect(repositorio).to have_received(:save).with(alien)
  end

  it 'no deberia guardar nada si no le pasan peliculas' do
    allow(repositorio).to receive(:save)

    peliculas.guardar_todas([])

    expect(repositorio).not_to have_received(:save)
  end

  it 'deberia buscar una pelicula por su identificador' do
    allow(repositorio).to receive(:buscar_con_identificador).with('nf-0001').and_return(matrix)

    expect(peliculas.pelicula_con_identificador('nf-0001')).to eq matrix
  end

  it 'deberia devolver nil si no existe una pelicula con ese identificador' do
    allow(repositorio).to receive(:buscar_con_identificador).with('nf-9999').and_return(nil)

    expect(peliculas.pelicula_con_identificador('nf-9999')).to be_nil
  end

  it 'deberia devolver todas las peliculas' do
    allow(repositorio).to receive(:all).and_return([matrix, alien])

    expect(peliculas.todas).to eq [matrix, alien]
  end
end
