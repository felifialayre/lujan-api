require 'spec_helper'
require_relative '../likes/likes_helper'
require_relative '../../../dominio/visualizaciones/historial_de_visualizaciones'

describe HistorialDeVisualizaciones do
  def historial_con(vistos)
    described_class.new(vistos.map { |visto| Visualizacion.new(juan, visto) })
  end

  it 'una pelicula cuenta como vista cuando hay una visualizacion de ella' do
    matrix = pelicula('pel-001')

    expect(historial_con([matrix]).vio?(matrix)).to be true
    expect(historial_con([]).vio?(matrix)).to be false
  end

  it 'una serie esta vista si el cliente vio todos sus capitulos' do
    dark = serie_de(2)

    expect(historial_con([capitulo(dark, 1), capitulo(dark, 2)]).vio?(dark)).to be true
    expect(historial_con([capitulo(dark, 1)]).vio?(dark)).to be false
  end
end
