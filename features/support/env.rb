# rubocop:disable all
ENV['APP_MODE'] = 'test'
require 'rack/test'
require 'rspec/expectations'
require_relative '../../app.rb'
require 'faraday'
require_relative '../../doubles/notificador_en_memoria'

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
  Sinatra::Application.set :sistema, Sistema.new(RepositorioUsuarios.new, RepositorioPeliculas.new,
                                                 RepositorioSeries.new,
                                                 RepositorioVisualizaciones.new, @notificador)
end

After do |_scenario|
  post '/reset'
end
