# Errores de usuario
class EmailInvalido < StandardError; end

# Errores de lote

class LoteDemasiadoGrande < StandardError; end
class LoteVacio < StandardError; end
class LoteInvalido < StandardError; end

# Errores de película
class PeliculaInvalida < StandardError
  def motivo
    raise 'Subclass must implement'
  end
end

class CamposFaltantes < PeliculaInvalida
  def motivo
    'campos_faltantes'
  end
end

class AnioInvalido < PeliculaInvalida
  def motivo
    'anio_invalido'
  end
end

# Errores de visualización

class UsuarioNoRegistrado < StandardError; end
class PeliculaInexistente < StandardError; end

# Errores de calificación

class ErrorDeCalificacion < StandardError; end

# Errores de notificación

class ErrorAlNotificar < StandardError; end
