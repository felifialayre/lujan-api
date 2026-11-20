require 'spec_helper'
require_relative '../../../dominio/calificaciones/pedido_de_calificacion'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/peliculas/pelicula'

describe PedidoDeCalificacion do
  let(:usuario) { Usuario.new('juan@test.com', 123, 1) }
  let(:pelicula) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2) }
  let(:visualizacion) { Visualizacion.new(usuario, pelicula, 10) }
  let(:pedido) { described_class.new(visualizacion) }

  it 'deberia conocer la visualizacion que se quiere calificar' do
    expect(pedido.visualizacion).to eq visualizacion
  end

  it 'debería exponer el chat_id asociada a la calificacion' do
    expect(pedido.chat_id).to eq usuario.chat_id
  end

  it 'deberia conocer el titulo del contenido a calificar' do
    expect(pedido.titulo).to eq 'Matrix'
  end

  it 'deberia ofrecer unicamente las calificaciones del 1 al 5' do
    expect(pedido.opciones.keys).to eq %w[1 2 3 4 5]
  end

  it 'deberia traducir el botón por su valor real' do
    expect(pedido.opciones.values).to eq [1, 2, 3, 4, 5]
  end
end
