require 'integration_helper'
require_relative '../../persistencia/estado_de_la_base'
require_relative '../../doubles/base_de_datos_caida'

describe 'EstadoDeLaBase', :integration do
  it 'no levanta error cuando la base responde' do
    expect { EstadoDeLaBase.new(DB).verificar_disponibilidad }.not_to raise_error
  end

  it 'levanta ServicioNoDisponible cuando la base falla' do
    expect { EstadoDeLaBase.new(BaseDeDatosCaida.new).verificar_disponibilidad }
      .to raise_error(ServicioNoDisponible, 'Servicio no disponible')
  end
end
