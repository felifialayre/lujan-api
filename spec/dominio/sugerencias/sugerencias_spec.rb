require 'spec_helper'
require_relative '../likes/likes_helper'
require_relative '../../../dominio/sugerencias/sugerencias'
require_relative '../../../dominio/novedades/novedades'

describe Sugerencias do
  let(:chat_id) { 123 }
  let(:novedades) { instance_double(Novedades) }
  let(:sugerencias) { described_class.new(novedades) }
  let(:stranger) { pelicula('pel-001') }
  let(:gambito) { pelicula('pel-004') }

  it 'sugiere una novedad' do
    allow(novedades).to receive(:recientes).with(chat_id).and_return([stranger, gambito])

    expect(sugerencias.para(chat_id)).to eq [stranger]
  end
end
