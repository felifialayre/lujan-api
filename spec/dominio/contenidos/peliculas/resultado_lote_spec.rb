require 'spec_helper'
require_relative '../../../../dominio/contenidos/peliculas/resultado_lote'
require_relative '../../../../conectores/datos_de_pelicula'
require_relative '../../../../dominio/contenidos/catalogo'
require_relative '../../../../dominio/contenidos/series/capitulo'
require_relative '../../../../persistencia/repositorio_peliculas'
require_relative '../../../../persistencia/repositorio_series'
require_relative '../../../../doubles/proveedor_de_fecha_fijo'

describe ResultadoLote do
  let(:repositorio_peliculas) { instance_double(RepositorioPeliculas) }
  let(:repositorio_series) { instance_double(RepositorioSeries) }
  let(:proveedor_de_fecha) { ProveedorDeFechaFijo.new(Date.new(2026, 11, 10)) }
  let(:catalogo) do
    Catalogo.desde_repositorios(repositorio_peliculas, repositorio_series, proveedor_de_fecha)
  end

  before do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
  end

  it 'deberia rechazar una pelicula cuyo identificador es de un capitulo' do
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador)
      .with('cap-012-01').and_return(Capitulo.new('cap-012-01', 'Capitulo 1'))
    datos = [DatosDePelicula.new('Matrix', 'cap-012-01', 1999, 'Ciencia ficción')]

    resultado = described_class.new(datos, catalogo)

    expect(resultado.aceptadas).to be_empty
    expect(resultado.rechazadas.first.motivo)
      .to eq ResultadoLote::MOTIVO_IDENTIFICADOR_EXISTENTE
  end

  it 'deberia aceptar una pelicula valida' do
    datos = [DatosDePelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')]

    resultado = described_class.new(datos, catalogo)

    expect(resultado.aceptadas.size).to eq 1
    expect(resultado.aceptadas.first.identificador).to eq 'nf-0001'
    expect(resultado).to be_exitoso
  end

  it 'deberia rechazar una pelicula con identificador existente' do
    existente = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('nf-0001').and_return(existente)
    datos = [DatosDePelicula.new('Inception', 'nf-0001', 2010, 'Acción')]

    resultado = described_class.new(datos, catalogo)

    expect(resultado.aceptadas).to be_empty
    expect(resultado.rechazadas.size).to eq 1
    expect(resultado.rechazadas.first.identificador).to eq 'nf-0001'
    expect(resultado.rechazadas.first.motivo)
      .to eq ResultadoLote::MOTIVO_IDENTIFICADOR_EXISTENTE
  end

  it 'deberia ser conflicto si todas las rechazadas son por identificador existente' do
    existente = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('nf-0001').and_return(existente)
    datos = [DatosDePelicula.new('Inception', 'nf-0001', 2010, 'Acción')]

    resultado = described_class.new(datos, catalogo)

    expect(resultado).to be_conflicto
    expect(resultado).to be_fallido
  end

  it 'no deberia ser conflicto si hay peliculas aceptadas' do
    existente = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('nf-0001').and_return(existente)
    datos = [DatosDePelicula.new('Inception', 'nf-0001', 2010, 'Acción'),
             DatosDePelicula.new('Matrix', 'nf-0002', 1999, 'Ciencia ficción')]

    resultado = described_class.new(datos, catalogo)

    expect(resultado).not_to be_conflicto
    expect(resultado).to be_parcial
  end

  it 'no deberia ser conflicto si el rechazo es por campos faltantes' do
    datos = [DatosDePelicula.new(nil, 'nf-0001', 1999, 'Acción')]

    resultado = described_class.new(datos, catalogo)

    expect(resultado).not_to be_conflicto
    expect(resultado).to be_fallido
  end

  it 'deberia rechazar todas las apariciones de un identificador repetido' do
    datos = [
      DatosDePelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción'),
      DatosDePelicula.new('Inception', 'nf-0001', 2010, 'Acción'),
      DatosDePelicula.new('Interstellar', 'nf-0002', 2014, 'Ciencia ficción')
    ]

    resultado = described_class.new(datos, catalogo)

    expect(resultado).to be_parcial
    expect(resultado.aceptadas.map(&:identificador)).to eq ['nf-0002']
    expect(resultado.rechazadas.map(&:identificador)).to eq %w[nf-0001 nf-0001]
    expect(resultado.rechazadas.map(&:motivo))
      .to all(eq ResultadoLote::MOTIVO_IDENTIFICADOR_REPETIDO)
  end

  it 'deberia aceptar un lote de 3 peliculas validas' do
    datos = [
      DatosDePelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción'),
      DatosDePelicula.new('Inception', 'nf-0002', 2010, 'Acción'),
      DatosDePelicula.new('Interstellar', 'nf-0003', 2014, 'Ciencia ficción')
    ]

    resultado = described_class.new(datos, catalogo)

    expect(resultado.aceptadas.size).to eq 3
    expect(resultado).to be_exitoso
  end

  it 'deberia rechazar una pelicula con campos faltantes' do
    datos = [DatosDePelicula.new(nil, 'nf-0099', 1999, 'Acción')]

    resultado = described_class.new(datos, catalogo)

    expect(resultado.aceptadas).to be_empty
    expect(resultado.rechazadas.size).to eq 1
    expect(resultado.rechazadas.first.posicion).to eq 0
    expect(resultado.rechazadas.first.identificador).to eq 'nf-0099'
    expect(resultado.rechazadas.first.motivo).to eq 'campos_faltantes'
  end

  it 'deberia aceptar las validas de un lote con una invalida' do
    datos = [
      DatosDePelicula.new('Matrix', 'nf-0001', 1999, 'Acción'),
      DatosDePelicula.new(nil, 'nf-0099', 1999, 'Acción')
    ]

    resultado = described_class.new(datos, catalogo)

    expect(resultado).to be_parcial
    expect(resultado.aceptadas.size).to eq 1
    expect(resultado.aceptadas.first.identificador).to eq 'nf-0001'
  end

  it 'deberia ser fallido si todas las peliculas son invalidas' do
    datos = [
      DatosDePelicula.new(nil, 'nf-0098', 1999, 'Acción'),
      DatosDePelicula.new('Matrix', 'nf-0099', 1999, nil)
    ]

    resultado = described_class.new(datos, catalogo)

    expect(resultado).to be_fallido
    expect(resultado.aceptadas).to be_empty
    expect(resultado).not_to be_parcial
  end

  it 'deberia rechazar un lote vacio' do
    expect { described_class.new([], catalogo) }
      .to raise_error(LoteVacio, 'El lote no puede estar vacío')
  end

  it 'deberia rechazar un lote de mas de 100 peliculas' do
    datos = (1..101).map do |numero|
      DatosDePelicula.new('Matrix', "nf-#{numero}", 1999, 'Acción')
    end

    expect { described_class.new(datos, catalogo) }
      .to raise_error(LoteDemasiadoGrande,
                      'No se pueden dar de alta más de 100 películas en un lote')
  end
end
