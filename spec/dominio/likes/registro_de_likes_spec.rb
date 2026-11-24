require 'spec_helper'
require 'date'
require_relative '../../../dominio/likes/registro_de_likes'
require_relative '../../../dominio/tiempo/semana'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../dominio/contenidos/series/serie'
require_relative '../../../dominio/contenidos/series/temporada'
require_relative '../../../dominio/contenidos/series/capitulo'

describe RegistroDeLikes do
  let(:hoy) { Date.new(2026, 11, 17) }
  let(:semana) { Semana.terminada_el(hoy) }
  let(:juan) { Usuario.new('juan@test.com', 123, 1) }
  let(:ana) { Usuario.new('ana@test.com', 456, 2) }
  let(:matrix) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }

  def calificada(usuario, visualizable, nota, fecha = hoy)
    visualizacion = Visualizacion.new(usuario, visualizable)
    visualizacion.calificar(nota, fecha)
    visualizacion
  end

  it 'deberia informar el identificador de su contenido' do
    registro = described_class.new(matrix, [calificada(juan, matrix, 4)], semana)

    expect(registro.identificador_de_contenido).to eq 'pel-001'
  end

  it 'cuenta como like una pelicula calificada con 4' do
    registro = described_class.new(matrix, [calificada(juan, matrix, 4)], semana)

    expect(registro.contenido).to eq matrix
    expect([registro.likes, registro.dislikes, registro.neutrales]).to eq [1, 0, 0]
  end

  it 'cuenta como neutral una pelicula calificada con 3' do
    registro = described_class.new(matrix, [calificada(juan, matrix, 3)], semana)

    expect([registro.likes, registro.dislikes, registro.neutrales]).to eq [0, 0, 1]
  end

  it 'cuenta como dislike una pelicula calificada con 2' do
    registro = described_class.new(matrix, [calificada(juan, matrix, 2)], semana)

    expect([registro.likes, registro.dislikes, registro.neutrales]).to eq [0, 1, 0]
  end

  it 'no puede crearse sin opiniones' do
    expect { described_class.new(matrix, [], semana) }.to raise_error(RegistroDeLikesVacio)
  end

  it 'cuenta solo las calificaciones de la semana' do
    calificadas = [calificada(juan, matrix, 4, Date.new(2026, 11, 9)), calificada(ana, matrix, 2)]

    registro = described_class.new(matrix, calificadas, semana)

    expect([registro.likes, registro.dislikes, registro.neutrales]).to eq [0, 1, 0]
  end

  it 'suma las opiniones de varios clientes' do
    calificadas = [calificada(juan, matrix, 5), calificada(ana, matrix, 4)]

    registro = described_class.new(matrix, calificadas, semana)

    expect([registro.likes, registro.dislikes, registro.neutrales]).to eq [2, 0, 0]
  end

  it 'cuenta una sola opinion por cliente en una serie, con el promedio de la semana' do
    capitulos = (1..10).map { |numero| Capitulo.new("ser-001-t1-c#{numero}", "Capitulo #{numero}") }
    dark = Serie.new('Dark', 'ser-001', '2017', 'Misterio', [Temporada.new(1, capitulos)])
    calificadas = [calificada(juan, capitulos[0], 1, Date.new(2026, 10, 18)),
                   calificada(juan, capitulos[1], 4), calificada(juan, capitulos[2], 3)]

    registro = described_class.new(dark, calificadas, semana)

    expect([registro.likes, registro.dislikes, registro.neutrales]).to eq [0, 0, 1]
  end
end
