Sequel.migration do
  up do
    # El estado se lee del puntaje, sin puntaje está pendiente y sino está calificada.
    # Las descartadas no tienen puntaje, así que quedan pendientes de calificar.
    alter_table(:visualizaciones) do
      drop_column :estado_calificacion
    end
  end

  down do
    add_column :visualizaciones, :estado_calificacion, String, default: 'pendiente'
    from(:visualizaciones).exclude(calificacion: nil).update(estado_calificacion: 'calificada')
    alter_table(:visualizaciones) do
      set_column_not_null :estado_calificacion
    end
  end
end
