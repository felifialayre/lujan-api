Sequel.migration do
  up do
    alter_table(:visualizaciones) do
      add_column :estado_calificacion, String, null: false, default: 'pendiente'
    end
    from(:visualizaciones).update(estado_calificacion: 'descartada')
    # setteamos las visualizaciones ya registradas como no calificables
  end

  down do
    alter_table(:visualizaciones) do
      drop_column :estado_calificacion
    end
  end
end
