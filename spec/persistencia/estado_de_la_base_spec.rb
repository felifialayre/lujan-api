require 'integration_helper'
require_relative '../../persistencia/estado_de_la_base'

describe 'EstadoDeLaBase', :integration do
  it 'no levanta error cuando la base responde' do
    expect { EstadoDeLaBase.new(DB).verificar_disponibilidad }.not_to raise_error
  end
end
