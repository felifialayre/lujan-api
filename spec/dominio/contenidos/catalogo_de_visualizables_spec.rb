require 'spec_helper'
require_relative '../../../dominio/contenidos/catalogo_de_visualizables'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../persistencia/repositorio_peliculas'
require_relative '../../../persistencia/repositorio_series'

describe CatalogoDeVisualizables do
  let(:repositorio_peliculas) { instance_double(RepositorioPeliculas) }
  let(:repositorio_series) { instance_double(RepositorioSeries) }
  let(:catalogo) { described_class.new(repositorio_peliculas, repositorio_series) }

  it 'deberia indicar que un identificador de pelicula esta en uso' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('nf-0001').and_return(Pelicula.new('Matrix', 'nf-0001', 1999, 'Accion'))

    expect(catalogo.identificador_en_uso?('nf-0001')).to be true
  end
end
