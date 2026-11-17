require 'integration_helper'
require_relative '../../dominio/contenidos/peliculas/pelicula'
require_relative '../../persistencia/repositorio_peliculas'

describe RepositorioPeliculas, :integration do
  let(:repositorio) { described_class.new }

  it 'guardar una pelicula asignandole un id y recuperarla con sus datos' do
    pelicula = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')

    repositorio.save(pelicula)

    expect(pelicula.id).not_to be_nil

    recuperada = repositorio.find(pelicula.id)
    expect(recuperada.titulo).to eq 'Matrix'
    expect(recuperada.identificador).to eq 'nf-0001'
    expect(recuperada.anio).to eq 1999
    expect(recuperada.genero).to eq 'Ciencia ficción'
  end

  it 'guardar una pelicula nueva con la fecha de carga que trae' do
    pelicula = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')
    pelicula.cargada_el(Date.new(2026, 11, 1))

    repositorio.save(pelicula)

    expect(repositorio.find(pelicula.id).created_on).to eq Date.new(2026, 11, 1)
  end

  it 'conservar la fecha de alta de una pelicula al volver a guardarla' do
    pelicula = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')
    repositorio.save(pelicula)
    recuperada = repositorio.buscar_con_identificador('nf-0001')
    recuperada.created_on = Date.new(2020, 1, 15)

    repositorio.save(recuperada)

    expect(repositorio.buscar_con_identificador('nf-0001').created_on).to eq Date.new(2020, 1, 15)
  end

  it 'buscar una pelicula por su identificador' do
    repositorio.save(Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción'))

    resultado = repositorio.buscar_con_identificador('nf-0001')

    expect(resultado.titulo).to eq 'Matrix'
    expect(resultado.identificador).to eq 'nf-0001'
  end

  it 'buscar pelicular por su identificador, cuando no existe, devuelve nil' do
    resultado = repositorio.buscar_con_identificador('nf-0001')
    expect(resultado).to be_nil
  end
end
