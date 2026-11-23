require 'spec_helper'
require_relative '../../../dominio/mi_lista/mi_lista'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/peliculas/pelicula'

describe MiLista do
  let(:cliente) { Usuario.new('juan@test.com', 123, 1) }
  let(:pelicula) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }
  let(:mi_lista) { described_class.new(cliente) }

  it 'deberia agregar un contenido a mi lista' do
    mi_lista.agregar(pelicula)

    expect(mi_lista.contenidos).to eq [pelicula]
  end

  it 'deberia conservar los contenidos que ya tenia al agregar uno nuevo' do
    alien = Pelicula.new('Alien', 'pel-002', 1979, 'Terror')
    mi_lista = described_class.new(cliente, [alien])

    mi_lista.agregar(pelicula)

    expect(mi_lista.contenidos).to eq [alien, pelicula]
  end

  it 'deberia rechazar un contenido que ya esta en mi lista' do
    mi_lista = described_class.new(cliente, [pelicula])

    expect { mi_lista.agregar(pelicula) }
      .to raise_error(ContenidoYaEnMiLista, 'El contenido ya está en mi lista')
    expect(mi_lista.contenidos).to eq [pelicula]
  end
end
