require 'spec_helper'
require_relative '../../../dominio/calificaciones/pedido_de_calificacion'

describe PedidoDeCalificacion do
  it 'deberia representar un pedido con las opciones de calificacion' do
    pedido = described_class.new(123, 'pel-001', 'Matrix')

    expect(pedido.chat_id).to eq 123
    expect(pedido.identificador).to eq 'pel-001'
    expect(pedido.titulo).to eq 'Matrix'
    expect(pedido.opciones).to eq ['1', '2', '3', '4', '5', 'No calificar']
  end
end
