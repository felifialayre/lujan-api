require 'spec_helper'
require_relative 'likes_helper'
require_relative '../../../dominio/likes/calificaciones_del_cliente'

describe CalificacionesDelCliente do
  let(:matrix) { pelicula }
  let(:dark) { serie_de(10) }

  def calificaciones(*visualizaciones)
    described_class.new(visualizaciones, semana)
  end

  it 'aportan a una pelicula calificada en la semana' do
    expect(calificaciones(calificada(juan, matrix, 4)).aportan_a?(matrix)).to be true
  end

  it 'no aportan a una pelicula calificada antes de la semana' do
    expect(calificaciones(calificada(juan, matrix, 4, hace_un_mes)).aportan_a?(matrix)).to be false
  end

  it 'tienen como promedio la nota de la pelicula' do
    expect(calificaciones(calificada(juan, matrix, 4)).promedio).to eq 4
  end

  it 'aportan a una serie con el 30% de los capitulos calificados y uno en la semana' do
    resultado = calificaciones(calificada(juan, capitulo(dark, 1), 1, hace_un_mes),
                               calificada(juan, capitulo(dark, 2), 4),
                               calificada(juan, capitulo(dark, 3), 4))

    expect(resultado.aportan_a?(dark)).to be true
  end

  it 'no aportan a una serie con menos del 30% de los capitulos calificados' do
    resultado = calificaciones(calificada(juan, capitulo(dark, 1), 5),
                               calificada(juan, capitulo(dark, 2), 5))

    expect(resultado.aportan_a?(dark)).to be false
  end

  it 'no cuentan dos veces el mismo capitulo para el 30%' do
    resultado = calificaciones(calificada(juan, capitulo(dark, 1), 5),
                               calificada(juan, capitulo(dark, 1), 5),
                               calificada(juan, capitulo(dark, 2), 5))

    expect(resultado.aportan_a?(dark)).to be false
  end

  it 'no aportan a una serie sin capitulos calificados en la semana' do
    resultado = calificaciones(calificada(juan, capitulo(dark, 1), 5, hace_un_mes),
                               calificada(juan, capitulo(dark, 2), 5, hace_un_mes),
                               calificada(juan, capitulo(dark, 3), 5, hace_un_mes))

    expect(resultado.aportan_a?(dark)).to be false
  end

  it 'promedian solo las notas de la semana' do
    resultado = calificaciones(calificada(juan, capitulo(dark, 1), 1, hace_un_mes),
                               calificada(juan, capitulo(dark, 2), 4),
                               calificada(juan, capitulo(dark, 3), 3))

    expect(resultado.promedio).to eq 3.5
  end
end
