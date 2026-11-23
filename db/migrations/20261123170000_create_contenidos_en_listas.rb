Sequel.migration do
  up do
    create_table(:contenidos_en_listas) do
      primary_key :id
      foreign_key :lista_id, :listas, null: false, on_delete: :cascade
      String :identificador_contenido, null: false
      Date :created_on
      index %i[lista_id identificador_contenido], unique: true
    end
  end

  down do
    drop_table(:contenidos_en_listas)
  end
end
