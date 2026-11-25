# ------ Errores de usuario ------
class EmailInvalido < StandardError; end

class ChatIdYaRegistrado < StandardError
  def initialize(mensaje = 'El chat_id ya está registrado')
    super
  end

  def motivo
    'chat_id_ya_registrado'
  end
end

# ------  Errores de lote ------

class LoteDemasiadoGrande < StandardError; end
class LoteVacio < StandardError; end
class LoteInvalido < StandardError; end

#  ------ Errores de contenido ------
class ContenidoInvalido < StandardError
  def motivo
    raise 'Subclass must implement'
  end
end

class CamposFaltantes < ContenidoInvalido
  def motivo
    'campos_faltantes'
  end
end

class AnioInvalido < ContenidoInvalido
  def motivo
    'anio_invalido'
  end
end

class TemporadaRepetida < ContenidoInvalido
  def motivo
    'temporada_repetida'
  end
end

class CapituloRepetido < ContenidoInvalido
  def motivo
    'capitulo_repetido'
  end
end

class LimiteDeMiniserieSuperado < ContenidoInvalido
  def motivo
    'limite_de_miniserie_superado'
  end
end

class IdentificadorExistente < ContenidoInvalido
  def motivo
    'identificador_existente'
  end
end

class ContenidoInexistente < ContenidoInvalido
  def initialize(mensaje = 'El contenido no existe')
    super
  end

  def motivo
    'contenido_inexistente'
  end
end

class TituloDeBusquedaFaltante < ContenidoInvalido
  def motivo
    'titulo_faltante'
  end
end

class SerieInexistente < ContenidoInvalido
  def motivo
    'serie_inexistente'
  end
end

class MiniserieInexistente < ContenidoInvalido
  def motivo
    'miniserie_inexistente'
  end
end

# ------  Errores de mi lista ------

class ContenidoYaEnMiLista < StandardError
  def initialize(mensaje = 'El contenido ya está en mi lista')
    super
  end

  def motivo
    'contenido_ya_en_mi_lista'
  end
end

class ContenidoYaVisto < StandardError
  def initialize(mensaje = 'El cliente ya vio el contenido')
    super
  end

  def motivo
    'contenido_ya_visto'
  end
end

# ------  Errores de visualización ------

class UsuarioNoRegistrado < StandardError
  def initialize(mensaje = 'El usuario no está registrado')
    super
  end

  def motivo
    'usuario_no_registrado'
  end
end

class VisualizableInexistente < StandardError; end
class VisualizacionInexistente < StandardError; end

#  ------ Errores de calificación ------

class ErrorDeCalificacion < StandardError; end

# ------  Errores de notificación ------

class ErrorAlNotificar < StandardError; end

# ------  Errores de likes ------

class RegistroDeLikesVacio < StandardError; end
