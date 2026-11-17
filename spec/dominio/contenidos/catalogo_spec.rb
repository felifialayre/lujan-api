require 'spec_helper'
require_relative '../../../dominio/contenidos/catalogo'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../dominio/contenidos/series/capitulo'
require_relative '../../../dominio/errores'
require_relative '../../../persistencia/repositorio_peliculas'
require_relative '../../../persistencia/repositorio_series'

describe Catalogo do
  let(:repositorio_peliculas) { instance_double(RepositorioPeliculas) }
  let(:repositorio_series) { instance_double(RepositorioSeries) }
  let(:catalogo) { described_class.desde_repositorios(repositorio_peliculas, repositorio_series) }

  it 'deberia indicar que un identificador de pelicula esta en uso' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('nf-0001').and_return(Pelicula.new('Matrix', 'nf-0001', 1999, 'Accion'))

    expect(catalogo.identificador_en_uso?('nf-0001')).to be true
  end

  it 'deberia indicar que un identificador de capitulo esta en uso' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador)
      .with('cap-012-01').and_return(Capitulo.new('cap-012-01', 'Capitulo 1'))

    expect(catalogo.identificador_en_uso?('cap-012-01')).to be true
  end

  it 'deberia encontrar una pelicula por su identificador' do
    pelicula = Pelicula.new('Matrix', 'nf-0001', 1999, 'Accion')
    allow(repositorio_peliculas).to receive(:buscar_con_identificador)
      .with('nf-0001').and_return(pelicula)

    expect(catalogo.buscar_con_identificador('nf-0001')).to eq pelicula
  end

  it 'deberia encontrar un capitulo por su identificador' do
    capitulo = Capitulo.new('cap-012-01', 'Capitulo 1')
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador)
      .with('cap-012-01').and_return(capitulo)

    expect(catalogo.buscar_con_identificador('cap-012-01')).to eq capitulo
  end

  it 'no deberia encontrar nada si el identificador no es de una pelicula ni de un capitulo' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)

    expect(catalogo.buscar_con_identificador('no-existe')).to be_nil
  end

  it 'deberia rechazar capitulos cuyo identificador ya esta en uso' do
    allow(repositorio_peliculas).to receive(:buscar_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador).and_return(nil)
    allow(repositorio_series).to receive(:buscar_capitulo_con_identificador)
      .with('cap-001').and_return(Capitulo.new('cap-001', 'Capitulo 1'))
    disponible = Capitulo.new('cap-002', 'Capitulo 2')
    ocupado = Capitulo.new('cap-001', 'Capitulo 1')

    expect { catalogo.validar_disponibilidad_de([disponible, ocupado]) }
      .to raise_error CapituloRepetido
  end
end
