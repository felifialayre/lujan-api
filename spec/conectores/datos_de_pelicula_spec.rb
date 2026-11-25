require 'spec_helper'
require_relative '../../conectores/datos_de_pelicula'

describe DatosDePelicula do
  it 'deberia construirse desde un hash' do
    datos = described_class.desde_hash({ titulo: 'Matrix', id_contenido_visualizable: 'nf-0001',
                                         anio: 1999, genero: 'Ciencia ficción' })

    expect(datos.titulo).to eq 'Matrix'
    expect(datos.identificador).to eq 'nf-0001'
    expect(datos.anio).to eq 1999
    expect(datos.genero).to eq 'Ciencia ficción'
  end

  it 'deberia dejar en nil el campo que el hash no trae' do
    datos = described_class.desde_hash({ id_contenido_visualizable: 'nf-0001', anio: 1999,
                                         genero: 'Ciencia ficción' })

    expect(datos.titulo).to be_nil
    expect(datos.identificador).to eq 'nf-0001'
  end

  it 'deberia rechazar un lote que no vino en el request' do
    expect { described_class.desde_lote(nil) }
      .to raise_error(LoteInvalido, DatosDePelicula::MENSAJE_LOTE_INVALIDO)
  end

  it 'deberia construir un lote con un dato por cada hash' do
    lote = described_class.desde_lote([{ titulo: 'Matrix', id_contenido_visualizable: 'nf-0001',
                                         anio: 1999, genero: 'Ciencia ficción' },
                                       { titulo: 'Inception', id_contenido_visualizable: 'nf-0002',
                                         anio: 2010, genero: 'Acción' }])

    expect(lote.size).to eq 2
    expect(lote.first.titulo).to eq 'Matrix'
    expect(lote.first.identificador).to eq 'nf-0001'
    expect(lote.last.titulo).to eq 'Inception'
    expect(lote.last.identificador).to eq 'nf-0002'
  end
end
