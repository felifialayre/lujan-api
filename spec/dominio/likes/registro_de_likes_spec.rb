require 'spec_helper'
require_relative '../../../dominio/likes/registro_de_likes'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/peliculas/pelicula'

describe RegistroDeLikes do
  let(:juan) { Usuario.new('juan@test.com', 123, 1) }
  let(:matrix) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }

  def calificada(usuario, visualizable, nota)
    visualizacion = Visualizacion.new(usuario, visualizable)
    visualizacion.calificar(nota)
    visualizacion
  end

  it 'cuenta como like una pelicula calificada con 4' do
    registro = described_class.new(matrix, [calificada(juan, matrix, 4)])

    expect(registro.contenido).to eq matrix
    expect([registro.likes, registro.dislikes, registro.neutrales]).to eq [1, 0, 0]
  end

  it 'cuenta como neutral una pelicula calificada con 3' do
    registro = described_class.new(matrix, [calificada(juan, matrix, 3)])

    expect([registro.likes, registro.dislikes, registro.neutrales]).to eq [0, 0, 1]
  end

  it 'cuenta como dislike una pelicula calificada con 2' do
    registro = described_class.new(matrix, [calificada(juan, matrix, 2)])

    expect([registro.likes, registro.dislikes, registro.neutrales]).to eq [0, 1, 0]
  end

  it 'no puede crearse sin opiniones' do
    expect { described_class.new(matrix, []) }.to raise_error(RegistroDeLikesVacio)
  end
end
