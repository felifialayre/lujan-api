require 'spec_helper'
require 'date'
require_relative '../../../dominio/likes/registro_de_likes'
require_relative '../../../dominio/tiempo/semana'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/peliculas/pelicula'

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
end
