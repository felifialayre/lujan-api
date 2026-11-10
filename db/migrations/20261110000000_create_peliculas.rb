Sequel.migration do
  up do
    create_table(:peliculas) do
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
    drop_table(:peliculas)
  end
end
