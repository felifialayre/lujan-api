Sequel.migration do
  up do
    add_column :visualizaciones, :identificador_visualizable, String
    # Las visualizaciones ya registradas son todas de películas: les copiamos su identificador.
    from(:visualizaciones).update(identificador_visualizable: from(:peliculas)
      .where(id: Sequel[:visualizaciones][:pelicula_id]).select(:identificador))
    alter_table(:visualizaciones) do
      set_column_not_null :identificador_visualizable
      drop_column :pelicula_id
    end
  end

  down do
    add_column :visualizaciones, :pelicula_id, Integer
    from(:visualizaciones).update(pelicula_id: from(:peliculas)
      .where(identificador: Sequel[:visualizaciones][:identificador_visualizable]).select(:id))
    # Las visualizaciones que no son de películas (o sea las de capítulos) no existían antes de esta
    # migración -> no tienen a dónde volver: se eliminan.
    from(:visualizaciones).where(pelicula_id: nil).delete
    alter_table(:visualizaciones) do
      set_column_not_null :pelicula_id
      add_foreign_key [:pelicula_id], :peliculas
      drop_column :identificador_visualizable
    end
  end
end
