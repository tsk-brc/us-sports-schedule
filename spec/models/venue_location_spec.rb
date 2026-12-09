require 'rails_helper'

RSpec.describe VenueLocation do
  describe '.from_espn' do
    def location(address) = described_class.from_espn(address)

    it 'reads a state code' do
      expect(location('city' => 'Cincinnati', 'state' => 'OH', 'country' => 'USA'))
        .to have_attributes(city: 'Cincinnati', state: 'OH', country: 'USA', time_zone: 'America/New_York')
    end

    it 'reads a full state name without a country' do
      expect(location('city' => 'Baltimore', 'state' => 'Maryland')).to have_attributes(state: 'MD', country: 'USA')
    end

    it 'reads the state from the city when soccer puts it there' do
      expect(location('city' => 'Houston, Texas', 'country' => 'USA'))
        .to have_attributes(city: 'Houston', state: 'TX', time_zone: 'America/Chicago')
    end

    it 'treats the District of Columbia as a state' do
      expect(location('city' => 'Washington, District of Columbia', 'country' => 'USA'))
        .to have_attributes(city: 'Washington', state: 'DC')
      expect(location('city' => 'Washington', 'state' => 'DC')).to have_attributes(state: 'DC')
    end

    it 'puts Canadian venues in Canada without a state' do
      expect(location('city' => 'Montreal', 'state' => 'QC', 'country' => 'Canada'))
        .to have_attributes(state: nil, country: 'Canada', time_zone: 'America/Toronto')
      expect(location('city' => 'Toronto', 'state' => 'ON'))
        .to have_attributes(state: nil, country: 'Canada', time_zone: 'America/Toronto')
    end

    it 'uses the time zone of cities in the other zone of a split state' do
      expect(location('city' => 'El Paso', 'state' => 'TX').time_zone).to eq('America/Denver')
      expect(location('city' => 'Knoxville', 'state' => 'TN').time_zone).to eq('America/New_York')
      expect(location('city' => 'Nashville', 'state' => 'TN').time_zone).to eq('America/Chicago')
    end

    it 'keeps overseas venues out of every state' do
      expect(location('city' => 'London', 'country' => 'England'))
        .to have_attributes(state: nil, country: 'England', time_zone: 'Europe/London')
    end

    it 'keeps US territories out of every state' do
      expect(location('city' => 'San Juan', 'state' => 'PR'))
        .to have_attributes(state: nil, country: 'Puerto Rico', time_zone: 'America/Puerto_Rico')
    end

    it 'falls back to Eastern time when the location is unknown' do
      expect(location(nil)).to have_attributes(city: nil, state: nil, country: nil, time_zone: 'America/New_York')
    end
  end

  describe '#display' do
    it 'shows the state for US venues and the country elsewhere' do
      expect(described_class.from_espn('city' => 'Cincinnati', 'state' => 'OH').display).to eq('Cincinnati, OH')
      expect(described_class.from_espn('city' => 'London', 'country' => 'England').display).to eq('London, England')
    end
  end
end
