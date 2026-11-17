require 'spec_helper'
require 'date'
require_relative '../../../dominio/novedades/novedades'
require_relative '../../../dominio/contenidos/catalogo'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../dominio/contenidos/series/serie'
require_relative '../../../dominio/contenidos/series/temporada'
require_relative '../../../dominio/contenidos/series/capitulo'
require_relative '../../../dominio/usuarios/clientes'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../doubles/proveedor_de_fecha_fijo'

describe Novedades do
  let(:chat_id) { 123 }
  let(:catalogo) { instance_double(Catalogo) }
  let(:clientes) { instance_double(Clientes) }
  let(:proveedor_de_fecha) { ProveedorDeFechaFijo.new(Date.new(2026, 11, 15)) }
  let(:novedades) { described_class.new(catalogo, clientes, proveedor_de_fecha) }

  before do
    allow(clientes).to receive(:cliente_con_chat_id)
      .with(chat_id).and_return(Usuario.new('juan@gmail.com', chat_id))
  end

  def pelicula_cargada_el(fecha)
    pelicula = Pelicula.new('Matrix', 'nf-0001', 1999, 'Ciencia ficción')
    pelicula.created_on = fecha
    pelicula
  end

  def serie_cargada_el(fecha)
    temporada = Temporada.new(1, [Capitulo.new('ser-001-t1-c1', 'Capitulo 1')])
    serie = Serie.new('Dark', 'ser-001', '2017', 'Misterio', [temporada])
    serie.created_on = fecha
    serie
  end

  def catalogo_con(peliculas: [], series: [])
    allow(catalogo).to receive(:todas_las_peliculas).and_return(peliculas)
    allow(catalogo).to receive(:todas_las_series).and_return(series)
  end

  it 'reune las peliculas y las series del catalogo' do
    pelicula = pelicula_cargada_el(Date.new(2026, 11, 12))
    serie = serie_cargada_el(Date.new(2026, 11, 14))
    catalogo_con(peliculas: [pelicula], series: [serie])

    expect(novedades.recientes(chat_id)).to eq [pelicula, serie]
  end

  it 'deja afuera el contenido cargado hace mas de 7 dias' do
    matrix = pelicula_cargada_el(Date.new(2026, 11, 12))
    alien = pelicula_cargada_el(Date.new(2026, 11, 1))
    catalogo_con(peliculas: [matrix, alien])

    expect(novedades.recientes(chat_id)).to eq [matrix]
  end

  it 'incluye el contenido cargado hace exactamente 7 dias' do
    up = pelicula_cargada_el(Date.new(2026, 11, 8))
    catalogo_con(peliculas: [up])

    expect(novedades.recientes(chat_id)).to eq [up]
  end

  it 'si no hay contenido de la semana devuelve el mas reciente del catalogo' do
    alien = pelicula_cargada_el(Date.new(2026, 11, 1))
    dark = serie_cargada_el(Date.new(2026, 10, 20))
    catalogo_con(peliculas: [alien], series: [dark])

    expect(novedades.recientes(chat_id)).to eq [alien]
  end

  it 'si el catalogo esta vacio no devuelve nada' do
    catalogo_con(peliculas: [], series: [])

    expect(novedades.recientes(chat_id)).to eq []
  end

  it 'rechaza a un cliente que no esta registrado' do
    allow(clientes).to receive(:cliente_con_chat_id).with(999).and_return(nil)

    expect { novedades.recientes(999) }
      .to raise_error(UsuarioNoRegistrado, 'El usuario no está registrado')
  end
end
