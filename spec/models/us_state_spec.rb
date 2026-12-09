require 'rails_helper'

RSpec.describe UsState do
  it 'has the 50 states and D.C.' do
    expect(described_class.all.size).to eq(51)
    expect(described_class.find('dc').name).to eq('District of Columbia')
  end

  describe '.lookup' do
    it 'finds a state by code or name in any case' do
      expect(described_class.lookup('oh').code).to eq('OH')
      expect(described_class.lookup('new york').code).to eq('NY')
    end

    it 'returns nil for anything else' do
      expect(described_class.lookup('ON')).to be_nil
      expect(described_class.lookup('')).to be_nil
    end
  end
end
