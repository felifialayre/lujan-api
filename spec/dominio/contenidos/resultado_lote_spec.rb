require 'spec_helper'
require_relative '../../../dominio/contenidos/resultado_lote'
require_relative '../../../dominio/contenidos/datos_de_pelicula'
require_relative '../../../persistencia/repositorio_peliculas'

describe ResultadoLote do
  let(:repositorio_peliculas) { instance_double(RepositorioPeliculas) }

  it 'deberia aceptar una pelicula valida' do
    datos = [DatosDePelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')]

    resultado = described_class.new(datos, repositorio_peliculas)

    expect(resultado.aceptadas.size).to eq 1
    expect(resultado.aceptadas.first.identificador).to eq 'nf-0001'
    expect(resultado).to be_exitoso
  end
end
