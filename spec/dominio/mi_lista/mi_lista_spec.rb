require 'spec_helper'
require_relative '../../../dominio/mi_lista/mi_lista'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/visualizaciones/historial_de_visualizaciones'

describe MiLista do
  let(:cliente) { Usuario.new('juan@test.com', 123, 1) }
  let(:pelicula) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }
  let(:mi_lista) { described_class.new(cliente) }

  def historial_con(vistos)
    HistorialDeVisualizaciones.new(vistos.map { |visto| Visualizacion.new(cliente, visto) })
  end

  it 'deberia agregar un contenido a mi lista' do
    mi_lista.agregar(pelicula, historial_con([]))

    expect(mi_lista.contenidos).to eq [pelicula]
  end

  it 'deberia conservar los contenidos que ya tenia al agregar uno nuevo' do
    alien = Pelicula.new('Alien', 'pel-002', 1979, 'Terror')
    mi_lista = described_class.new(cliente, [alien])

    mi_lista.agregar(pelicula, historial_con([]))

    expect(mi_lista.contenidos).to eq [alien, pelicula]
  end

  it 'deberia rechazar un contenido que ya esta en mi lista' do
    mi_lista = described_class.new(cliente, [pelicula])

    expect { mi_lista.agregar(pelicula, historial_con([])) }
      .to raise_error(ContenidoYaEnMiLista, 'El contenido ya está en mi lista')
    expect(mi_lista.contenidos).to eq [pelicula]
  end

  it 'informa contenido_ya_en_mi_lista como motivo del rechazo' do
    mi_lista = described_class.new(cliente, [pelicula])

    expect { mi_lista.agregar(pelicula, historial_con([])) }
      .to raise_error(ContenidoYaEnMiLista) do |error|
        expect(error.motivo).to eq 'contenido_ya_en_mi_lista'
      end
  end

  it 'deberia rechazar un contenido que el cliente ya vio' do
    expect { mi_lista.agregar(pelicula, historial_con([pelicula])) }
      .to raise_error(ContenidoYaVisto, 'El cliente ya vio el contenido')
    expect(mi_lista.contenidos).to be_empty
  end

  it 'informa contenido_ya_visto como motivo del rechazo' do
    expect { mi_lista.agregar(pelicula, historial_con([pelicula])) }
      .to raise_error(ContenidoYaVisto) do |error|
        expect(error.motivo).to eq 'contenido_ya_visto'
      end
  end

  it 'deberia sacar un contenido de mi lista y dejar el resto igual' do
    alien = Pelicula.new('Alien', 'pel-002', 1979, 'Terror')
    mi_lista = described_class.new(cliente, [pelicula, alien])

    mi_lista.sacar('pel-001')

    expect(mi_lista.contenidos).to eq [alien]
  end

  it 'deberia dejar mi lista igual al sacar un contenido que no estaba' do
    mi_lista = described_class.new(cliente, [pelicula])

    mi_lista.sacar('pel-002')

    expect(mi_lista.contenidos).to eq [pelicula]
  end
end
