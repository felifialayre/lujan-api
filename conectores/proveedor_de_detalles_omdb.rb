require 'faraday'
require 'json'
require 'semantic_logger'
require_relative '../dominio/contenidos/proveedor_de_detalles'
require_relative '../dominio/contenidos/informacion_de_omdb'

class ProveedorDeDetallesOMDB < ProveedorDeDetalles
  URL_BASE = 'https://www.omdbapi.com'.freeze
  RESPUESTA_EXITOSA = 'True'.freeze

  def initialize(api_key, url_base = URL_BASE, logger: SemanticLogger['ProveedorDeDetallesOMDB'])
    super()
    @api_key = api_key
    @url_base = url_base
    @conexion = Faraday.new do |faraday|
      faraday.response :logger, logger, headers: false, bodies: true, log_level: :info do |log|
        log.filter(/(apikey=)[^&\s]+/, '\1[FILTRADO]')
      end
    end
  end

  def informacion_de(titulo)
    cuerpo = JSON.parse(consultar(titulo).body)
    return InformacionDeOmdb.vacia unless cuerpo['Response'] == RESPUESTA_EXITOSA

    informacion_desde(cuerpo)
  rescue Faraday::Error, JSON::ParserError
    # En caso de error en el pedido simplemente
    # devolvemos la info vacía
    InformacionDeOmdb.vacia
  end

  private

  def consultar(titulo)
    @conexion.get(@url_base, { apikey: @api_key, t: titulo })
  end

  # OMDB manda "N/A" cuando no tiene el dato y "N/A".to_i daria 0
  def entero(valor)
    valor.to_s.match?(/\A\d+\z/) ? valor.to_i : nil
  end

  def informacion_desde(cuerpo)
    InformacionDeOmdb.new(cuerpo['Director'], cuerpo['Language'], cuerpo['Runtime'],
                          entero(cuerpo['totalSeasons']), nil)
  end
end
