require 'spec_helper'
require 'date'
require_relative '../../../dominio/likes/likes_de_la_semana'
require_relative '../../../dominio/contenidos/catalogo'
require_relative '../../../dominio/visualizaciones/visualizaciones'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../doubles/proveedor_de_fecha_fijo'

describe LikesDeLaSemana do
  let(:catalogo) { instance_double(Catalogo) }
  let(:visualizaciones) { instance_double(Visualizaciones) }
  let(:proveedor_de_fecha) { ProveedorDeFechaFijo.new(Date.new(2026, 11, 17)) }
  let(:likes) { described_class.new(catalogo, visualizaciones, proveedor_de_fecha) }
  let(:matrix) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }

  it 'arma el informe de la semana con los contenidos del catalogo y sus calificaciones' do
    calificada = Visualizacion.new(Usuario.new('juan@test.com', 123, 1), matrix)
    calificada.calificar(4, Date.new(2026, 11, 17))
    allow(catalogo).to receive(:todas_las_peliculas).and_return([matrix])
    allow(catalogo).to receive(:todas_las_series).and_return([])
    allow(visualizaciones).to receive(:calificadas).and_return([calificada])

    informe = likes.informe

    expect(informe.desde).to eq Date.new(2026, 11, 10)
    expect(informe.hasta).to eq Date.new(2026, 11, 17)
    expect(informe.registros.map(&:likes)).to eq [1]
  end
end
