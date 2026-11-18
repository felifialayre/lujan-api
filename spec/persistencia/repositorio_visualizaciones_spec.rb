require 'integration_helper'
require 'date'
require_relative '../../dominio/visualizaciones/visualizacion'
require_relative '../../dominio/usuarios/usuario'
require_relative '../../dominio/contenidos/peliculas/pelicula'
require_relative '../../dominio/contenidos/series/serie'
require_relative '../../dominio/contenidos/series/temporada'
require_relative '../../dominio/contenidos/series/capitulo'
require_relative '../../persistencia/repositorio_series'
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

    visualizacion.calificar(4, Date.new(2026, 11, 17))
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
    calificada.registrar_calificacion(4, Date.new(2026, 11, 17))
    repositorio.save(calificada)
    ultima = repositorio.save(Visualizacion.new(usuario, pelicula))

    pendientes = repositorio.pendientes_de(usuario)

    expect(pendientes.map(&:id)).to eq [ultima.id, primera.id]
  end

  it 'deberia guardar y recuperar la visualizacion de un capitulo' do
    usuario = Usuario.new('juan@test.com', 123)
    RepositorioUsuarios.new.save(usuario)
    capitulo = Capitulo.new('ser-001-t1-c1', 'Capitulo 1')
    serie = Serie.new('Dark', 'ser-001', '2017', 'Misterio', [Temporada.new(1, [capitulo])])
    RepositorioSeries.new.save(serie)

    visualizacion = Visualizacion.new(usuario, capitulo)
    repositorio.save(visualizacion)
    recuperada = repositorio.find(visualizacion.id)

    expect(recuperada.visualizable).to be_a Capitulo
    expect(recuperada.visualizable.identificador).to eq 'ser-001-t1-c1'
    expect(recuperada.visualizable.titulo).to eq 'Capitulo 1'
  end

  it 'deberia buscar todas las visualizaciones de un usuario' do
    juan = Usuario.new('juan@test.com', 123)
    RepositorioUsuarios.new.save(juan)
    ana = Usuario.new('ana@test.com', 456)
    RepositorioUsuarios.new.save(ana)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    RepositorioPeliculas.new.save(pelicula)
    primera = repositorio.save(Visualizacion.new(juan, pelicula))
    segunda = repositorio.save(Visualizacion.new(juan, pelicula))
    repositorio.save(Visualizacion.new(ana, pelicula))

    visualizaciones = repositorio.de_usuario(juan)

    expect(visualizaciones.map(&:id)).to contain_exactly(primera.id, segunda.id)
  end

  it 'deberia buscar solo las visualizaciones calificadas' do
    usuario = Usuario.new('juan@test.com', 123)
    RepositorioUsuarios.new.save(usuario)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    RepositorioPeliculas.new.save(pelicula)
    repositorio.save(Visualizacion.new(usuario, pelicula))
    calificada = Visualizacion.new(usuario, pelicula)
    calificada.calificar(4, Date.new(2026, 11, 17))
    repositorio.save(calificada)

    expect(repositorio.calificadas.map(&:id)).to eq [calificada.id]
  end

  it 'deberia guardar y recuperar la fecha de la calificacion' do
    usuario = Usuario.new('juan@test.com', 123)
    RepositorioUsuarios.new.save(usuario)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    RepositorioPeliculas.new.save(pelicula)
    visualizacion = Visualizacion.new(usuario, pelicula)
    visualizacion.registrar_calificacion(4, Date.new(2026, 11, 10))
    repositorio.save(visualizacion)

    expect(repositorio.find(visualizacion.id).fecha_de_calificacion).to eq Date.new(2026, 11, 10)
  end
end
