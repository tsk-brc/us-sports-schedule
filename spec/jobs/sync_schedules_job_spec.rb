require 'rails_helper'

RSpec.describe SyncSchedulesJob do
  let(:importer) { instance_double(ScheduleImporter) }
  let(:today) { Date.new(2026, 12, 13) }

  before do
    described_class.request_interval = 0
    allow(ScheduleImporter).to receive(:new).and_return(importer)
    allow(importer).to receive(:import) do |league, date|
      ScheduleImporter::Result.new(league: league.key, date:, imported: 0, deleted: 0)
    end
    allow(Team).to receive(:refresh_home_locations!)
  end

  after { described_class.request_interval = 0.5 }

  around do |example|
    travel_to(Time.find_zone('America/New_York').local(2026, 12, 13, 23, 30)) { example.run }
  end

  it 'imports every day of the range for each league, counting days in Eastern time' do
    described_class.perform_now(1, 2, leagues: %w[nfl nba])

    %w[nfl nba].each do |key|
      ((today - 1)..(today + 2)).each do |date|
        expect(importer).to have_received(:import).with(League.find(key), date)
      end
    end
    expect(importer).to have_received(:import).exactly(8).times
    expect(Team).to have_received(:refresh_home_locations!)
  end

  it 'goes on after a failure and raises at the end' do
    allow(importer).to receive(:import).with(League.find('nfl'), today).and_raise(Espn::Client::Error, 'HTTP 500')

    expect { described_class.perform_now(0, 1, leagues: %w[nfl]) }
      .to raise_error(described_class::SyncError, /nfl 2026-12-13: HTTP 500/)
    expect(importer).to have_received(:import).with(League.find('nfl'), today + 1)
    expect(Team).to have_received(:refresh_home_locations!)
  end
end
