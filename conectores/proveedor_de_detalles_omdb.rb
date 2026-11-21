require 'faraday'
require 'json'
require_relative '../dominio/contenidos/proveedor_de_detalles'
require_relative '../dominio/contenidos/informacion_de_omdb'

class ProveedorDeDetallesOMDB < ProveedorDeDetalles
  URL_BASE = 'https://www.omdbapi.com'.freeze

  def initialize(api_key, url_base = URL_BASE)
    super()
    @api_key = api_key
    @url_base = url_base
  end

  def informacion_de(titulo)
    informacion_desde(JSON.parse(consultar(titulo).body))
  end

  private

  def consultar(titulo)
    Faraday.get(@url_base, { apikey: @api_key, t: titulo })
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
