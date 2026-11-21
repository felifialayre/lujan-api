require 'spec_helper'
require_relative '../../../dominio/contenidos/detalles'
require_relative '../../../dominio/contenidos/catalogo'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../dominio/contenidos/informacion_de_omdb'
require_relative '../../../doubles/proveedor_de_detalles_en_memoria'

describe Detalles do
  let(:matrix) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }
  let(:catalogo) { instance_double(Catalogo, contenido_con_identificador: matrix) }
  let(:proveedor) { ProveedorDeDetallesEnMemoria.new }

  it 'deberia armar el detalle del contenido con la informacion de su titulo' do
    proveedor.informacion_para('Matrix',
                               InformacionDeOmdb.new('Lana Wachowski', 'Inglés', '136 min',
                                                     nil, nil))

    detalle = described_class.new(catalogo, proveedor).de_contenido('pel-001')

    expect(detalle.titulo).to eq 'Matrix'
    expect(detalle.datos.map(&:valor)).to eq ['Lana Wachowski', 'Inglés', '136 min']
  end
end
