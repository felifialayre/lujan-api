require 'integration_helper'
require_relative '../../dominio/visualizaciones/visualizacion'
require_relative '../../dominio/usuarios/usuario'
require_relative '../../dominio/contenidos/peliculas/pelicula'
require_relative '../../persistencia/repositorio_visualizaciones'

describe RepositorioVisualizaciones, :integration do
  let(:repositorio) { described_class.new }

  it 'deberia guardar y recuperar una visualizacion' do
    usuario = Usuario.new('juan@test.com', 123)
    RepositorioUsuarios.new.save(usuario)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    RepositorioPeliculas.new.save(pelicula)

    visualizacion = Visualizacion.new(usuario, pelicula)
    repositorio.save(visualizacion)
    recuperada = repositorio.find(visualizacion.id)

    expect(visualizacion.id).not_to be_nil
    expect(recuperada.usuario.id).to eq usuario.id
    expect(recuperada.visualizable.id).to eq pelicula.id
  end

  it 'deberia guardar y recuperar la calificacion de una visualizacion' do
    usuario = Usuario.new('juan@test.com', 123)
    RepositorioUsuarios.new.save(usuario)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    RepositorioPeliculas.new.save(pelicula)
    visualizacion = Visualizacion.new(usuario, pelicula)
    repositorio.save(visualizacion)

    visualizacion.calificar(4)
    repositorio.save(visualizacion)

    expect(repositorio.find(visualizacion.id).calificacion).to eq 4
  end

  it 'deberia guardar y recuperar una visualizacion descartada' do
    usuario = Usuario.new('juan@test.com', 123)
    RepositorioUsuarios.new.save(usuario)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    RepositorioPeliculas.new.save(pelicula)
    visualizacion = Visualizacion.new(usuario, pelicula)
    repositorio.save(visualizacion)

    visualizacion.descartar_calificacion
    repositorio.save(visualizacion)

    expect(repositorio.find(visualizacion.id).estado).to eq 'descartada'
  end

  it 'deberia buscar las visualizaciones de un usuario para una pelicula' do
    usuario = Usuario.new('juan@test.com', 123)
    RepositorioUsuarios.new.save(usuario)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    RepositorioPeliculas.new.save(pelicula)
    visualizacion = Visualizacion.new(usuario, pelicula)
    repositorio.save(visualizacion)

    encontradas = repositorio.buscar_de(usuario, pelicula)

    expect(encontradas.map(&:id)).to eq [visualizacion.id]
  end

  it 'deberia buscar las pendientes de un usuario, de la mas reciente a la mas vieja' do
    usuario = Usuario.new('juan@test.com', 123)
    RepositorioUsuarios.new.save(usuario)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    RepositorioPeliculas.new.save(pelicula)
    primera = repositorio.save(Visualizacion.new(usuario, pelicula))
    calificada = Visualizacion.new(usuario, pelicula)
    calificada.registrar_calificacion(4)
    repositorio.save(calificada)
    ultima = repositorio.save(Visualizacion.new(usuario, pelicula))

    pendientes = repositorio.pendientes_de(usuario)

    expect(pendientes.map(&:id)).to eq [ultima.id, primera.id]
  end
end
