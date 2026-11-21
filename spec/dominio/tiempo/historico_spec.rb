require 'spec_helper'
require 'date'
require_relative '../../../dominio/tiempo/historico'

describe Historico do
  let(:historico) { described_class.new(Date.new(2026, 11, 21)) }

  it 'incluye cualquier fecha hasta hoy' do
    expect(historico.incluye?(Date.new(1990, 1, 1))).to be true
    expect(historico.incluye?(Date.new(2026, 11, 21))).to be true
  end

  it 'no incluye fechas posteriores a hoy' do
    expect(historico.incluye?(Date.new(2026, 11, 22))).to be false
  end
end
