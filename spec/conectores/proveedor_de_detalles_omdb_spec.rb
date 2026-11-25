require 'spec_helper'
require 'webmock/rspec'
require 'logger'
require 'stringio'
require_relative '../../conectores/proveedor_de_detalles_omdb'

describe ProveedorDeDetallesOMDB do
  let(:api_key) { 'fake_key' }
  let(:omdb) { described_class.new(api_key) }

  def stub_omdb(titulo, cuerpo)
    stub_request(:get, described_class::URL_BASE)
      .with(query: { apikey: api_key, t: titulo })
      .to_return(body: cuerpo.to_json)
  end

  it 'deberia traer el director, el idioma original y la duracion de una pelicula' do
    stub_omdb('Matrix', { 'Response' => 'True', 'Director' => 'Lana Wachowski',
                          'Language' => 'Inglés', 'Runtime' => '136 min' })

    informacion = omdb.informacion_de('Matrix')

    expect(informacion.director.valor).to eq 'Lana Wachowski'
    expect(informacion.idioma_original.valor).to eq 'Inglés'
    expect(informacion.duracion.valor).to eq '136 min'
  end

  it 'deberia traer la cantidad de temporadas de una serie como un numero' do
    stub_omdb('Dark', { 'Response' => 'True', 'Director' => 'Baran bo Odar',
                        'Language' => 'Alemán', 'totalSeasons' => '3' })

    informacion = omdb.informacion_de('Dark')

    expect(informacion.temporadas.valor).to eq 3
  end

  it 'deberia no inventar temporadas cuando OMDB no las tiene' do
    stub_omdb('Matrix', { 'Response' => 'True', 'totalSeasons' => 'N/A' })

    expect(omdb.informacion_de('Matrix').temporadas).to be_nil
  end

  it 'deberia no traer nada cuando OMDB no conoce el titulo' do
    stub_omdb('Gambito de dama', { 'Response' => 'False', 'Error' => 'Movie not found!' })

    informacion = omdb.informacion_de('Gambito de dama')

    expect(informacion.director).to be_nil
    expect(informacion.idioma_original).to be_nil
    expect(informacion.duracion).to be_nil
  end

  it 'deberia no traer nada cuando OMDB no esta disponible' do
    stub_request(:get, described_class::URL_BASE)
      .with(query: { apikey: api_key, t: 'Matrix' }).to_timeout

    informacion = omdb.informacion_de('Matrix')

    expect(informacion.director).to be_nil
    expect(informacion.duracion).to be_nil
  end

  it 'deberia registrar la respuesta de OMDB' do
    log = StringIO.new
    stub_omdb('Matrix', { 'Response' => 'True', 'Director' => 'Lana Wachowski' })

    described_class.new(api_key, logger: Logger.new(log)).informacion_de('Matrix')

    expect(log.string).to include('"Director":"Lana Wachowski"')
  end

  it 'deberia registrar el pedido a OMDB sin mostrar la api key' do
    log = StringIO.new
    stub_omdb('Matrix', { 'Response' => 'True' })

    described_class.new(api_key, logger: Logger.new(log)).informacion_de('Matrix')

    expect(log.string).to include('apikey=[FILTRADO]')
    expect(log.string).not_to include(api_key)
  end
end
