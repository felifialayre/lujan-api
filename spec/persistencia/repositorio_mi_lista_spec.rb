require 'integration_helper'
require_relative '../../dominio/mi_lista/mi_lista'
require_relative '../../dominio/usuarios/usuario'
require_relative '../../persistencia/repositorio_mi_lista'

describe RepositorioMiLista, :integration do
  let(:repositorio) { described_class.new }
  let(:cliente) { RepositorioUsuarios.new.save(Usuario.new('juan@test.com', 123)) }

  it 'deberia guardar mi lista de un cliente asignandole un id' do
    mi_lista = repositorio.save(MiLista.new(cliente))

    expect(mi_lista.id).not_to be_nil
  end
end
