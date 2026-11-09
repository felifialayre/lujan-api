require 'spec_helper'
require_relative '../../dominio/sistema'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_usuarios'

describe Sistema do
  let(:repositorio_usuarios) { instance_double(RepositorioUsuarios) }
  let(:sistema) { described_class.new(repositorio_usuarios) }

  it 'deberia buscar un usuario por chat_id' do
    usuario = Usuario.new('juan@test.com', 123)
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(123).and_return(usuario)

    expect(sistema.buscar_usuario_por_chat_id(123)).to eq(usuario)
  end

  it 'deberia devolver nil si no existe un usuario con ese chat_id' do
    allow(repositorio_usuarios).to receive(:buscar_con_chat_id).with(999).and_return(nil)

    expect(sistema.buscar_usuario_por_chat_id(999)).to be_nil
  end

  it 'deberia crear un usuario con email y chat_id' do
    allow(repositorio_usuarios).to receive(:save) { |usuario| usuario }

    usuario = sistema.crear_usuario('juan@test.com', 123)

    expect(usuario.email).to eq 'juan@test.com'
    expect(usuario.chat_id).to eq 123
    expect(repositorio_usuarios).to have_received(:save).with(usuario)
  end

  it 'deberia rechazar la creacion sin chat_id' do
    expect { sistema.crear_usuario('juan@test.com', nil) }
      .to raise_error(ArgumentError, 'El chat_id es obligatorio')
  end

  it 'deberia rechazar la creacion sin email' do
    expect { sistema.crear_usuario(nil, 123) }
      .to raise_error(ArgumentError, 'El email es obligatorio')
  end
end
