require 'spec_helper'
require 'date'
require_relative '../../../dominio/tiempo/semana'

describe Semana do
  it 'va desde 7 dias antes hasta hoy' do
    semana = described_class.terminada_el(Date.new(2026, 11, 17))

    expect(semana.desde).to eq Date.new(2026, 11, 10)
    expect(semana.hasta).to eq Date.new(2026, 11, 17)
  end
end
