Sequel.migration do
  up do
    alter_table(:usuarios) do
      add_column :chat_id, :Bignum
      add_index :chat_id, unique: true
    end
  end

  down do
    alter_table(:usuarios) do
      drop_index :chat_id
      drop_column :chat_id
    end
  end
end
