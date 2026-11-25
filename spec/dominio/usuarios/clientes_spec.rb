require 'spec_helper'
require_relative '../../../dominio/usuarios/clientes'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../persistencia/repositorio_usuarios'

describe Clientes do
  let(:repositorio) { instance_double(RepositorioUsuarios) }
  let(:clientes) { described_class.new(repositorio) }

  it 'deberia registrar un cliente con su email y su chat_id' do
    allow(repositorio).to receive(:buscar_con_chat_id).with(123).and_return(nil)
    allow(repositorio).to receive(:save) { |usuario| usuario }

    usuario = clientes.registrar('juan@test.com', 123)

    expect(usuario.email).to eq 'juan@test.com'
    expect(usuario.chat_id).to eq 123
    expect(repositorio).to have_received(:save).with(usuario)
  end

  it 'deberia rechazar el registro con un chat_id ya registrado' do
    registrado = Usuario.new('juan@test.com', 123, 1)
    allow(repositorio).to receive(:buscar_con_chat_id).with(123).and_return(registrado)
    allow(repositorio).to receive(:save)

    expect { clientes.registrar('otro@test.com', 123) }
      .to raise_error(ChatIdYaRegistrado) do |error|
        expect(error.motivo).to eq 'chat_id_ya_registrado'
      end
    expect(repositorio).not_to have_received(:save)
  end

  it 'deberia rechazar el registro sin chat_id' do
    expect { clientes.registrar('juan@test.com', nil) }
      .to raise_error(ArgumentError, 'El chat_id es obligatorio')
  end

  it 'deberia rechazar el registro sin email' do
    expect { clientes.registrar(nil, 123) }
      .to raise_error(ArgumentError, 'El email es obligatorio')
  end

  it 'deberia buscar un cliente por su chat_id' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    allow(repositorio).to receive(:buscar_con_chat_id).with(123).and_return(usuario)

    expect(clientes.cliente_con_chat_id(123)).to eq usuario
  end

  it 'deberia devolver nil si no hay un cliente con ese chat_id' do
    allow(repositorio).to receive(:buscar_con_chat_id).with(999).and_return(nil)

    expect(clientes.cliente_con_chat_id(999)).to be_nil
  end

  it 'deberia buscar un cliente por su mail' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    allow(repositorio).to receive(:buscar_con_email).with('juan@test.com').and_return(usuario)

    expect(clientes.con_mail('juan@test.com')).to eq usuario
  end

  it 'deberia normalizar el mail antes de buscar' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    allow(repositorio).to receive(:buscar_con_email).with('juan@test.com').and_return(usuario)

    expect(clientes.con_mail('  Juan@Test.com  ')).to eq usuario
  end

  it 'deberia devolver nil si no hay un cliente con ese mail' do
    allow(repositorio).to receive(:buscar_con_email).with('nadie@test.com').and_return(nil)

    expect(clientes.con_mail('nadie@test.com')).to be_nil
  end

  it 'deberia devolver todos los clientes' do
    usuarios = [Usuario.new('juan@test.com', 123, 1), Usuario.new('ana@test.com', 456, 2)]
    allow(repositorio).to receive(:all).and_return(usuarios)

    expect(clientes.todos).to eq usuarios
  end

  it 'deberia rechazar un mail que no esta registrado' do
    allow(repositorio).to receive(:buscar_con_email).with('nadie@test.com').and_return(nil)

    expect { clientes.registrado_con_mail('nadie@test.com') }
      .to raise_error(UsuarioNoRegistrado, 'El usuario no está registrado')
  end

  it 'informa usuario_no_registrado como motivo del rechazo' do
    allow(repositorio).to receive(:buscar_con_chat_id).with(999).and_return(nil)

    expect { clientes.registrado_con_chat_id(999) }
      .to raise_error(UsuarioNoRegistrado) do |error|
        expect(error.motivo).to eq 'usuario_no_registrado'
      end
  end
end
