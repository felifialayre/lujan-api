Sequel.migration do
  up do
    # El tipo deja de derivarse de la cantidad de temporadas y capitulos, ahora se
    # declara en el alta. Lo que ya estaba cargado se dio de alta por a través de
    # /series por lo que inferimos que son todas series.
    add_column :series, :tipo, String, null: false, default: 'serie'
  end

  down do
    drop_column :series, :tipo
  end
end
