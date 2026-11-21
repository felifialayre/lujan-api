class Historico
  attr_reader :hasta

  def initialize(hasta)
    @hasta = hasta
  end

  def incluye?(_fecha)
    true
  end
end
