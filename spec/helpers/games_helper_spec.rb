require 'rails_helper'

RSpec.describe GamesHelper do
  describe '#game_time_label' do
    def label(zone, starts_at: Time.utc(2026, 12, 14, 1), time_tbd: false)
      helper.game_time_label(build(:game, starts_at:, time_tbd:, venue: build(:venue, time_zone: zone)))
    end

    it 'shows the venue local time with a generic zone name' do
      expect(label('America/New_York')).to eq('8:00 PM ET')
      expect(label('America/Chicago')).to eq('7:00 PM CT')
      expect(label('America/Los_Angeles')).to eq('5:00 PM PT')
      expect(label('America/Chicago', starts_at: Time.utc(2026, 7, 4, 0))).to eq('7:00 PM CT')
    end

    it 'keeps MST for Arizona, which has no daylight saving time' do
      expect(label('America/Phoenix', starts_at: Time.utc(2026, 7, 4, 2))).to eq('7:00 PM MST')
    end

    it 'shows TBD when the time is not set' do
      expect(label('America/New_York', time_tbd: true)).to eq('TBD')
    end
  end
end
