Sequel.migration do
  up do
    create_table(:listas) do
      primary_key :id
      foreign_key :usuario_id, :usuarios, null: false, unique: true, on_delete: :cascade
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:listas)
  end
end
