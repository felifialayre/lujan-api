# rubocop:disable all
ENV['APP_MODE'] = 'test'
ENV['TEST_ENDPOINTS'] = 'true'
require 'rack/test'
require 'rspec/expectations'
require_relative '../../app.rb'
require 'faraday'
require_relative '../../doubles/notificador_en_memoria'
require_relative '../../doubles/proveedor_de_fecha_fijo'
require_relative '../../doubles/base_de_datos_caida'
require_relative '../../doubles/proveedor_de_detalles_en_memoria'

DB = Configuration.db
Sequel.extension :migration
logger = Configuration.logger
db = Configuration.db
db.loggers << logger
Sequel::Migrator.run(db, 'db/migrations')


include Rack::Test::Methods
def app
  Sinatra::Application
end


Before do
  RepositorioVisualizaciones.new.delete_all
  RepositorioUsuarios.new.delete_all
  RepositorioSeries.new.delete_all
  RepositorioPeliculas.new.delete_all

  @notificador = NotificadorEnMemoria.new
  @proveedor_de_fecha = ProveedorDeFechaFijo.new(Date.today)
  @proveedor_de_detalles = ProveedorDeDetallesEnMemoria.new
  repositorios = Repositorios.new(RepositorioUsuarios.new, RepositorioPeliculas.new,
                                  RepositorioSeries.new, RepositorioVisualizaciones.new,
                                  RepositorioMiLista.new)
  Sinatra::Application.set :sistema, Sistema.new(repositorios, @notificador, @proveedor_de_fecha,
                                                 @proveedor_de_detalles)
end

After do |_scenario|
  post '/reset'
end
