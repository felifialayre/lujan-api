require 'spec_helper'
require_relative '../likes/likes_helper'
require_relative '../../../dominio/sugerencias/sugerencias'
require_relative '../../../dominio/novedades/novedades'
require_relative '../../../dominio/contenidos/catalogo'
require_relative '../../../dominio/usuarios/clientes'
require_relative '../../../dominio/visualizaciones/visualizaciones'
require_relative '../../../doubles/proveedor_de_fecha_fijo'

describe Sugerencias do
  let(:chat_id) { 123 }
  let(:catalogo) { instance_double(Catalogo) }
  let(:clientes) { instance_double(Clientes) }
  let(:visualizaciones) { instance_double(Visualizaciones) }
  let(:novedades) { instance_double(Novedades) }
  let(:sugerencias) do
    described_class.new(catalogo, clientes, visualizaciones, novedades,
                        ProveedorDeFechaFijo.new(hoy))
  end
  let(:stranger) { pelicula('pel-001') }
  let(:dark) { pelicula('pel-002') }
  let(:matrix) { pelicula('pel-003') }
  let(:gambito) { pelicula('pel-004') }
  let(:up) { pelicula('pel-005') }
  let(:ana) { Usuario.new('ana@test.com', 456, 2) }

  before do
    allow(clientes).to receive(:cliente_con_chat_id).with(chat_id).and_return(juan)
    allow(visualizaciones).to receive(:de_usuario).with(juan).and_return([])
  end

  it 'sugiere una novedad, el mas likeado de la semana y el mas likeado historico' do
    calificadas = [calificada(ana, dark, 5), calificada(juan, matrix, 5, hace_un_mes),
                   calificada(ana, matrix, 5, hace_un_mes)]
    allow(novedades).to receive(:recientes).with(chat_id).and_return([stranger])
    allow(catalogo).to receive(:todos_los_contenidos).and_return([stranger, dark, matrix])
    allow(visualizaciones).to receive(:calificadas).and_return(calificadas)

    expect(sugerencias.para(chat_id)).to eq [stranger, dark, matrix]
  end

  it 'no sugiere lo que ya vio' do
    allow(novedades).to receive(:recientes).with(chat_id).and_return([stranger])
    allow(catalogo).to receive(:todos_los_contenidos).and_return([stranger, dark])
    allow(visualizaciones).to receive(:calificadas).and_return([calificada(ana, dark, 5)])
    vio_dark = Visualizacion.new(juan, dark)
    allow(visualizaciones).to receive(:de_usuario).with(juan).and_return([vio_dark])

    expect(sugerencias.para(chat_id)).to eq [stranger]
  end

  it 'sin calificaciones sugiere novedades' do
    allow(novedades).to receive(:recientes).with(chat_id).and_return([stranger, gambito, up])
    allow(catalogo).to receive(:todos_los_contenidos).and_return([stranger, gambito, up])
    allow(visualizaciones).to receive(:calificadas).and_return([])

    expect(sugerencias.para(chat_id)).to eq [stranger, gambito, up]
  end
end
