require 'spec_helper'
require_relative '../likes/likes_helper'
require_relative '../../../dominio/sugerencias/sugerencias'
require_relative '../../../dominio/novedades/novedades'
require_relative '../../../dominio/contenidos/catalogo'
require_relative '../../../dominio/visualizaciones/visualizaciones'
require_relative '../../../doubles/proveedor_de_fecha_fijo'

describe Sugerencias do
  let(:chat_id) { 123 }
  let(:catalogo) { instance_double(Catalogo) }
  let(:visualizaciones) { instance_double(Visualizaciones) }
  let(:novedades) { instance_double(Novedades) }
  let(:sugerencias) do
    described_class.new(catalogo, visualizaciones, novedades, ProveedorDeFechaFijo.new(hoy))
  end
  let(:stranger) { pelicula('pel-001') }
  let(:dark) { pelicula('pel-002') }
  let(:matrix) { pelicula('pel-003') }
  let(:gambito) { pelicula('pel-004') }
  let(:ana) { Usuario.new('ana@test.com', 456, 2) }

  it 'sugiere una novedad' do
    allow(novedades).to receive(:recientes).with(chat_id).and_return([stranger, gambito])
    allow(catalogo).to receive(:todos_los_contenidos).and_return([stranger, gambito])
    allow(visualizaciones).to receive(:calificadas).and_return([])

    expect(sugerencias.para(chat_id)).to eq [stranger]
  end

  it 'sugiere una novedad, el mas likeado de la semana y el mas likeado historico' do
    calificadas = [calificada(ana, dark, 5), calificada(juan, matrix, 5, hace_un_mes),
                   calificada(ana, matrix, 5, hace_un_mes)]
    allow(novedades).to receive(:recientes).with(chat_id).and_return([stranger])
    allow(catalogo).to receive(:todos_los_contenidos).and_return([stranger, dark, matrix])
    allow(visualizaciones).to receive(:calificadas).and_return(calificadas)

    expect(sugerencias.para(chat_id)).to eq [stranger, dark, matrix]
  end
end
