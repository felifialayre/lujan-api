require 'integration_helper'
require_relative '../../dominio/visualizaciones/visualizacion'
require_relative '../../dominio/usuarios/usuario'
require_relative '../../dominio/contenidos/pelicula'
require_relative '../../persistencia/repositorio_visualizaciones'

describe RepositorioVisualizaciones, :integration do
  let(:repositorio) { described_class.new }

  it 'deberia guardar y recuperar una visualizacion' do
    usuario = Usuario.new('juan@test.com', 123)
    RepositorioUsuarios.new.save(usuario)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción')
    RepositorioPeliculas.new.save(pelicula)

    visualizacion = Visualizacion.new(usuario.id, pelicula.id)
    repositorio.save(visualizacion)
    recuperada = repositorio.find(visualizacion.id)

    expect(visualizacion.id).not_to be_nil
    expect(recuperada.usuario_id).to eq usuario.id
    expect(recuperada.pelicula_id).to eq pelicula.id
  end
end
