require 'spec_helper'
require_relative '../../../dominio/mi_lista/listas'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/usuarios/clientes'
require_relative '../../../dominio/contenidos/catalogo'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../persistencia/repositorio_mi_lista'

describe Listas do
  let(:repositorio) { instance_double(RepositorioMiLista) }
  let(:clientes) { instance_double(Clientes) }
  let(:catalogo) { instance_double(Catalogo) }
  let(:listas) { described_class.new(repositorio, clientes, catalogo) }

  let(:cliente) { Usuario.new('juan@test.com', 123, 1) }
  let(:pelicula) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }

  it 'deberia agregar el contenido a mi lista del cliente y guardarla' do
    allow(clientes).to receive(:registrado_con_chat_id).with(123).and_return(cliente)
    allow(catalogo).to receive(:contenido_con_identificador).with('pel-001').and_return(pelicula)
    allow(repositorio).to receive(:de_cliente).with(cliente).and_return(MiLista.new(cliente))
    allow(repositorio).to receive(:save)

    expect(listas.agregar_a_lista_de_cliente(123, 'pel-001')).to eq pelicula
    expect(repositorio).to have_received(:save).with(having_attributes(contenidos: [pelicula]))
  end
end
