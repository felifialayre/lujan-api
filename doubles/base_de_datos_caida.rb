require 'sequel'

class BaseDeDatosCaida
  def get(*)
    raise Sequel::DatabaseConnectionError, 'la base de datos no responde'
  end
end
