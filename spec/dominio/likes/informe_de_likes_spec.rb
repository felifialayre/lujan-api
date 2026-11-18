require 'spec_helper'
require 'date'
require_relative '../../../dominio/likes/informe_de_likes'
require_relative '../../../dominio/tiempo/semana'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/peliculas/pelicula'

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
end
