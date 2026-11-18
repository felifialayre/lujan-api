require 'spec_helper'
require 'date'
require_relative '../../../dominio/tiempo/semana'

describe Semana do
  it 'va desde 7 dias antes hasta hoy' do
    semana = described_class.terminada_el(Date.new(2026, 11, 17))

    expect(semana.desde).to eq Date.new(2026, 11, 10)
    expect(semana.hasta).to eq Date.new(2026, 11, 17)
  end

  it 'incluye desde hoy hasta hace exactamente 7 dias, pero no hace 8' do
    semana = described_class.terminada_el(Date.new(2026, 11, 17))

    expect(semana.incluye?(Date.new(2026, 11, 17))).to be true
    expect(semana.incluye?(Date.new(2026, 11, 10))).to be true
    expect(semana.incluye?(Date.new(2026, 11, 9))).to be false
  end
end
