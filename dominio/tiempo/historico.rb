class Historico
  attr_reader :hasta

  def initialize(hasta)
    @hasta = hasta
  end

  def incluye?(fecha)
    fecha <= hasta
  end
end
