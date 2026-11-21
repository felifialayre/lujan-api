require 'spec_helper'
require 'date'
require_relative '../../../dominio/likes/informe_de_likes'
require_relative '../../../dominio/tiempo/historico'
require_relative '../../../dominio/tiempo/semana'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../dominio/contenidos/series/serie'
require_relative '../../../dominio/contenidos/series/temporada'
require_relative '../../../dominio/contenidos/series/capitulo'

describe InformeDeLikes do
  let(:semana) { Semana.terminada_el(Date.new(2026, 11, 17)) }
  let(:juan) { Usuario.new('juan@test.com', 123, 1) }
  let(:matrix) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }

  def calificada(usuario, visualizable, nota)
    visualizacion = Visualizacion.new(usuario, visualizable)
    visualizacion.calificar(nota, Date.new(2026, 11, 17))
    visualizacion
  end

  it 'informa el rango de la semana y un registro por contenido calificado' do
    informe = described_class.new(semana, [matrix], [calificada(juan, matrix, 4)])

    expect(informe.desde).to eq Date.new(2026, 11, 10)
    expect(informe.hasta).to eq Date.new(2026, 11, 17)
    expect(informe.registros.map(&:contenido)).to eq [matrix]
    expect(informe.registros.first.likes).to eq 1
  end

  it 'no informa los contenidos sin calificaciones' do
    informe = described_class.new(semana, [matrix], [])

    expect(informe.registros).to be_empty
  end

  it 'le pasa a cada registro solo las calificaciones de su contenido' do
    alien = Pelicula.new('Alien', 'pel-002', 1979, 'Terror')
    calificadas = [calificada(juan, matrix, 5), calificada(juan, alien, 1)]

    informe = described_class.new(semana, [matrix, alien], calificadas)

    expect(informe.registros.map(&:contenido)).to eq [matrix, alien]
    expect(informe.registros.map(&:likes)).to eq [1, 0]
    expect(informe.registros.map(&:dislikes)).to eq [0, 1]
  end

  it 'junta los capitulos de una serie en un unico registro' do
    capitulos = (1..10).map { |numero| Capitulo.new("ser-001-t1-c#{numero}", "Capitulo #{numero}") }
    dark = Serie.new('Dark', 'ser-001', '2017', 'Misterio', [Temporada.new(1, capitulos)])
    calificadas = capitulos.first(3).map { |capitulo| calificada(juan, capitulo, 4) }

    informe = described_class.new(semana, [matrix, dark], calificadas)

    expect(informe.registros.map(&:contenido)).to eq [dark]
    expect(informe.registros.first.likes).to eq 1
  end

  it 'ordena los contenidos con likes de mas a menos likeado' do
    alien = Pelicula.new('Alien', 'pel-002', 1979, 'Terror')
    up = Pelicula.new('Up', 'pel-003', 2009, 'Animación')
    ana = Usuario.new('ana@test.com', 456, 2)
    calificadas = [calificada(juan, matrix, 5), calificada(juan, alien, 5),
                   calificada(ana, alien, 4), calificada(juan, up, 1)]
    informe = described_class.new(semana, [matrix, alien, up], calificadas)

    expect(informe.mas_likeados).to eq [alien, matrix]
  end

  it 'con un periodo historico cuenta las calificaciones de cualquier fecha' do
    vieja = Visualizacion.new(juan, matrix)
    vieja.calificar(5, Date.new(2020, 1, 1))
    informe = described_class.new(Historico.new(Date.new(2026, 11, 17)), [matrix], [vieja])

    expect(informe.mas_likeados).to eq [matrix]
  end
end
