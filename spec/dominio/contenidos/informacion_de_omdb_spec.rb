require 'spec_helper'
require_relative '../../../dominio/contenidos/informacion_de_omdb'

describe InformacionDeOmdb do
  it 'deberia fabricar un dato por cada campo que vino' do
    informacion = described_class.new('Lana Wachowski', 'Inglés', '136 min', 3, 26)

    expect(informacion.director.nombre).to eq 'director'
    expect(informacion.director.valor).to eq 'Lana Wachowski'
    expect(informacion.idioma_original.valor).to eq 'Inglés'
    expect(informacion.duracion.valor).to eq '136 min'
    expect(informacion.temporadas.valor).to eq 3
    expect(informacion.episodios.valor).to eq 26
  end

  it 'deberia no tener ningun dato cuando esta vacia' do
    informacion = described_class.vacia

    expect(informacion.director).to be_nil
    expect(informacion.idioma_original).to be_nil
    expect(informacion.duracion).to be_nil
    expect(informacion.temporadas).to be_nil
    expect(informacion.episodios).to be_nil
  end
end
