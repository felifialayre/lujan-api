require 'spec_helper'
require_relative '../likes/likes_helper'
require_relative '../../../dominio/sugerencias/sugerencia'
require_relative '../../../dominio/visualizaciones/historial_de_visualizaciones'

describe Sugerencia do
  let(:matrix) { pelicula('pel-001') }
  let(:alien) { pelicula('pel-002') }
  let(:up) { pelicula('pel-003') }
  let(:gambito) { pelicula('pel-004') }

  def historial_con(vistos)
    HistorialDeVisualizaciones.new(vistos.map { |visto| Visualizacion.new(juan, visto) })
  end

  it 'elige un solo contenido de cada lista de candidatos' do
    sugerencia = described_class.new(historial_con([]))
    sugerencia.elegir_de([matrix, alien])
    sugerencia.elegir_de([up, gambito])

    expect(sugerencia.contenidos).to eq [matrix, up]
  end

  it 'no elige un contenido que ya vio' do
    sugerencia = described_class.new(historial_con([matrix]))
    sugerencia.elegir_de([matrix, alien])

    expect(sugerencia.contenidos).to eq [alien]
  end

  it 'no elige dos veces el mismo contenido' do
    sugerencia = described_class.new(historial_con([]))
    sugerencia.elegir_de([matrix])
    sugerencia.elegir_de([pelicula('pel-001'), alien])

    expect(sugerencia.contenidos).to eq [matrix, alien]
  end

  it 'completa hasta 3 contenidos' do
    sugerencia = described_class.new(historial_con([]))
    sugerencia.elegir_de([matrix])
    sugerencia.completar_con([alien, up, gambito])

    expect(sugerencia.contenidos).to eq [matrix, alien, up]
  end

  it 'al completar no repite un contenido ya elegido' do
    sugerencia = described_class.new(historial_con([]))
    sugerencia.elegir_de([matrix])
    sugerencia.completar_con([matrix, alien, up])

    expect(sugerencia.contenidos).to eq [matrix, alien, up]
  end
end
