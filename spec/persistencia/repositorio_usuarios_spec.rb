require 'integration_helper'
require_relative '../../dominio/usuarios/usuario'
require_relative '../../persistencia/repositorio_usuarios'

describe 'RepositorioUsuarios', :integration do
  it 'deberia guardar y asignar id si el usuario es nuevo' do
    juan = Usuario.new('juan@test.com', 123)
    RepositorioUsuarios.new.save(juan)
    expect(juan.id).not_to be_nil
  end

  it 'deberia recuperar todos' do
    repositorio = RepositorioUsuarios.new
    cantidad_de_usuarios_iniciales = repositorio.all.size
    juan = Usuario.new('juan@test.com', 123)
    repositorio.save(juan)
    expect(repositorio.all.size).to be(cantidad_de_usuarios_iniciales + 1)
  end

  it 'deberia guardar y buscar un usuario por chat_id' do
    repositorio = RepositorioUsuarios.new
    repositorio.save(Usuario.new('juan@test.com', 123))

    encontrado = repositorio.buscar_con_chat_id(123)

    expect(encontrado.email).to eq('juan@test.com')
    expect(encontrado.chat_id).to eq(123)
  end

  it 'deberia guardar y buscar un usuario por email' do
    repositorio = RepositorioUsuarios.new
    repositorio.save(Usuario.new('juan@test.com', 123))

    encontrado = repositorio.buscar_con_email('juan@test.com')

    expect(encontrado.email).to eq('juan@test.com')
    expect(encontrado.chat_id).to eq(123)
  end

  it 'deberia devolver nil si no existe un usuario con ese email' do
    expect(RepositorioUsuarios.new.buscar_con_email('nadie@test.com')).to be_nil
  end
end
