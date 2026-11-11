require 'spec_helper'
require_relative '../../../dominio/calificaciones/pedido_de_calificacion'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/pelicula'

describe PedidoDeCalificacion do
  let(:usuario) { Usuario.new('juan@test.com', 123, 1) }
  let(:pelicula) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2) }
  let(:visualizacion) { Visualizacion.new(usuario, pelicula, 10) }
  let(:pedido) { described_class.new(visualizacion) }

  it 'deberia conocer la visualizacion que se quiere calificar' do
    expect(pedido.visualizacion).to eq visualizacion
  end
end
