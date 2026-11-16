require 'spec_helper'
require_relative '../../../dominio/usuarios/usuario'

describe Usuario do
  it 'expone el chat_id ademas del email' do
    usuario = described_class.new('juan@test.com', 123)

    expect(usuario.email).to eq 'juan@test.com'
    expect(usuario.chat_id).to eq 123
  end

  it 'no permite crear un usuario sin email' do
    expect { described_class.new(nil, 123) }.to raise_error(ArgumentError)
    expect { described_class.new('', 123) }.to raise_error(ArgumentError)
  end

  it 'no permite crear un usuario sin chat_id' do
    expect { described_class.new('juan@test.com', nil) }
      .to raise_error(ArgumentError, 'El chat_id es obligatorio')
  end

  it 'no permite crear un usuario con un mail de formato invalido' do
    expect { described_class.new('juan@com', 123) }
      .to raise_error(EmailInvalido, "El mail debe tener formato 'usuario@dominio.com'")
  end

  it 'deberia guardar el email en minusculas' do
    usuario = described_class.new('Juan@Test.com', 123)

    expect(usuario.email).to eq 'juan@test.com'
  end

  it 'deberia guardar el email sin espacios al inicio ni al final' do
    usuario = described_class.new('  juan@test.com  ', 123)

    expect(usuario.email).to eq 'juan@test.com'
  end
end
