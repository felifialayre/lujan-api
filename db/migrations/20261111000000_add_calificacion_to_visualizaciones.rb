Sequel.migration do
  up do
    alter_table(:visualizaciones) do
      add_column :calificacion, Integer, null: true
    end
  end

  down do
    alter_table(:visualizaciones) do
      drop_column :calificacion
    end
  end
end
