Sequel.migration do
  up do
    add_column :visualizaciones, :fecha_calificacion, Date
    ultima_actualizacion = Sequel.function(:coalesce, :updated_on, :created_on)
    from(:visualizaciones).where(estado_calificacion: 'calificada')
                          .update(fecha_calificacion: ultima_actualizacion)
  end

  down do
    drop_column :visualizaciones, :fecha_calificacion
  end
end
