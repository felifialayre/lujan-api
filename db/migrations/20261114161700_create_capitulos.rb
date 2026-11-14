Sequel.migration do
  up do
    create_table(:capitulos) do
      primary_key :id
      foreign_key :serie_id, :series, null: false, on_delete: :cascade
      Integer :numero_temporada, null: false
      String :identificador, null: false
      String :titulo, null: false
      Date :created_on
      Date :updated_on
      index :identificador, unique: true
      index %i[serie_id numero_temporada]
    end
  end

  down do
    drop_table(:capitulos)
  end
end
