require_relative 'mi_lista'
require_relative '../visualizaciones/historial_de_visualizaciones'

class Listas
  def initialize(repositorio_mi_lista, clientes, catalogo, visualizaciones)
    @repositorio_mi_lista = repositorio_mi_lista
    @clientes = clientes
    @catalogo = catalogo
    @visualizaciones = visualizaciones
  end

  def agregar_a_lista_de_cliente(chat_id, identificador)
    cliente = @clientes.registrado_con_chat_id(chat_id)
    contenido = @catalogo.contenido_con_identificador(identificador)
    mi_lista = @repositorio_mi_lista.de_cliente(cliente)
    mi_lista.agregar(contenido, historial_de(cliente))
    @repositorio_mi_lista.save(mi_lista)
    contenido
  end

  def sacar_de_lista_de_cliente(chat_id, identificador)
    mi_lista = lista_de_cliente(chat_id)
    mi_lista.sacar(identificador)
    @repositorio_mi_lista.save(mi_lista)
  end

  def lista_de_cliente(chat_id)
    @repositorio_mi_lista.de_cliente(@clientes.registrado_con_chat_id(chat_id))
  end

  private

  def historial_de(cliente)
    HistorialDeVisualizaciones.new(@visualizaciones.de_usuario(cliente))
  end
end
