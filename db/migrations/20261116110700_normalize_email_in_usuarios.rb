Sequel.migration do
  # Migracion irreversible por transformacion de datos
  up do
    from(:usuarios).update(email: Sequel.function(:lower, Sequel.function(:trim, :email)))
  end
end
