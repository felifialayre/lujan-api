require 'spec_helper'
require 'date'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/peliculas/pelicula'

describe Visualizacion do
  let(:hoy) { Date.new(2026, 11, 17) }

  it 'deberia exponer el usuario y el visualizable' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    expect(visualizacion.usuario).to eq usuario
    expect(visualizacion.visualizable).to eq pelicula
  end

  it 'no permite crear una visualizacion sin usuario' do
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)

    expect { described_class.new(nil, pelicula) }
      .to raise_error(ArgumentError, 'El usuario es obligatorio')
  end

  it 'no permite crear una visualizacion sin visualizable' do
    usuario = Usuario.new('juan@test.com', 123, 1)

    expect { described_class.new(usuario, nil) }
      .to raise_error(ArgumentError, 'El visualizable es obligatorio')
  end

  it 'deberia nacer pendiente de calificacion' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)

    visualizacion = described_class.new(usuario, pelicula)

    expect(visualizacion.estado).to eq 'pendiente'
  end

  it 'deberia recordar el puntaje con el que fue calificada' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    visualizacion.calificar(4, hoy)

    expect(visualizacion.calificacion).to eq 4
  end

  it 'deberia quedar calificada cuando recibe un puntaje' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    visualizacion.calificar(4, hoy)

    expect(visualizacion.estado).to eq 'calificada'
  end

  it 'deberia quedar descartada cuando el usuario decide no calificar' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    visualizacion.descartar_calificacion

    expect(visualizacion.estado).to eq 'descartada'
  end

  it 'deberia descartarse cuando la respuesta es la de no calificar' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    visualizacion.registrar_calificacion('no', hoy)

    expect(visualizacion.estado).to eq 'descartada'
  end

  it 'deberia calificarse cuando la respuesta es un puntaje' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    visualizacion.registrar_calificacion(4, hoy)

    expect(visualizacion.calificacion).to eq 4
  end

  it 'deberia poder reconstruirse en el estado en el que quedo' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)

    visualizacion = described_class.new(usuario, pelicula, 10, Calificada.new(4, hoy))

    expect(visualizacion.estado).to eq 'calificada'
    expect(visualizacion.calificacion).to eq 4
  end

  it 'deberia rechazar una respuesta mayor a 5' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    expect { visualizacion.registrar_calificacion(6, hoy) }.to raise_error(ErrorDeCalificacion)
  end

  it 'deberia rechazar una respuesta menor a 1' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    expect { visualizacion.registrar_calificacion(0, hoy) }.to raise_error(ErrorDeCalificacion)
  end

  it 'deberia rechazar una respuesta de texto' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    expect { visualizacion.registrar_calificacion('excelente', hoy) }
      .to raise_error(ErrorDeCalificacion)
  end

  it 'deberia seguir pendiente despues de una respuesta invalida' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    expect { visualizacion.registrar_calificacion(6, hoy) }.to raise_error(ErrorDeCalificacion)

    expect(visualizacion.estado).to eq 'pendiente'
    expect(visualizacion.calificacion).to be_nil
  end

  it 'deberia olvidar el puntaje anterior al decidir no calificar' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    visualizacion.registrar_calificacion(4, hoy)
    visualizacion.registrar_calificacion('no', hoy)

    expect(visualizacion.estado).to eq 'descartada'
    expect(visualizacion.calificacion).to be_nil
  end

  it 'deberia reemplazar el puntaje anterior por el nuevo' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    visualizacion.registrar_calificacion(4, hoy)
    visualizacion.registrar_calificacion(2, hoy)

    expect(visualizacion.estado).to eq 'calificada'
    expect(visualizacion.calificacion).to eq 2
  end

  it 'deberia poder calificarse despues de haber decidido no calificar' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    visualizacion.registrar_calificacion('no', hoy)
    visualizacion.registrar_calificacion(5, hoy)

    expect(visualizacion.estado).to eq 'calificada'
    expect(visualizacion.calificacion).to eq 5
  end

  it 'deberia estar respondida cuando fue calificada' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    visualizacion.registrar_calificacion(4, hoy)

    expect(visualizacion.respondida?).to be true
  end

  it 'deberia estar respondida cuando se decidio no calificar' do
    usuario = Usuario.new('juan@test.com', 123, 1)
    pelicula = Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2)
    visualizacion = described_class.new(usuario, pelicula)

    visualizacion.registrar_calificacion('no', hoy)

    expect(visualizacion.respondida?).to be true
  end
end
