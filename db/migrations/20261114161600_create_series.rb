Sequel.migration do
  up do
    create_table(:series) do
      primary_key :id
      String :identificador, null: false
      String :titulo, null: false
      Integer :anio, null: false
      String :genero, null: false
      Date :created_on
      Date :updated_on
      index :identificador, unique: true
    end
  end

  down do
    drop_table(:series)
  end
end
