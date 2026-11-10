Sequel.migration do
  up do
    drop_table(:contenidos)
  end

  down do
    create_table(:contenidos) do
      primary_key :id
      String :tipo, null: false
      String :identificador
      String :titulo
      Integer :anio
      String :genero
      Date :created_on
      Date :updated_on
    end
  end
end
