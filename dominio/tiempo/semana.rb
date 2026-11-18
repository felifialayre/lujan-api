class Semana
  DIAS_ANTERIORES = 7

  attr_reader :desde, :hasta

  def self.terminada_el(hoy)
    new(hoy - DIAS_ANTERIORES, hoy)
  end

  def initialize(desde, hasta)
    @desde = desde
    @hasta = hasta
  end

  def incluye?(fecha)
    fecha.between?(desde, hasta)
  end
end
