require 'spec_helper'
require_relative 'likes_helper'
require_relative '../../../dominio/likes/calificaciones_del_cliente'

describe CalificacionesDelCliente do
  let(:dark) { serie_de(10) }

  def calificaciones(*visualizaciones)
    described_class.new(visualizaciones, semana)
  end

  it 'promedian solo las notas de la semana' do
    resultado = calificaciones(calificada(juan, capitulo(dark, 1), 1, hace_un_mes),
                               calificada(juan, capitulo(dark, 2), 4),
                               calificada(juan, capitulo(dark, 3), 3))

    expect(resultado.promedio).to eq 3.5
  end
end
