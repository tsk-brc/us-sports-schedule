require 'rails_helper'

RSpec.describe Espn::Client do
  subject(:client) { described_class.new }

  let(:date) { Date.new(2026, 12, 13) }
  let(:url) { 'https://site.api.espn.com/apis/site/v2/sports/football/college-football/scoreboard' }
  let(:ncaaf) { League.find('ncaaf') }

  it 'requests one day of a group with a large limit' do
    stub = stub_request(:get, url).with(query: { dates: '20261213', limit: '1000', groups: '80' })
                                  .to_return(body: { events: [{ id: '1' }] }.to_json)

    expect(client.scoreboard(ncaaf, date:, group: '80')['events']).to eq([{ 'id' => '1' }])
    expect(stub).to have_been_requested
  end

  it 'leaves out groups when the league has none' do
    stub = stub_request(:get, 'https://site.api.espn.com/apis/site/v2/sports/football/nfl/scoreboard')
           .with(query: { dates: '20261213', limit: '1000' }).to_return(body: { events: [] }.to_json)

    client.scoreboard(League.find('nfl'), date:)

    expect(stub).to have_been_requested
  end

  it 'raises on an error status' do
    stub_request(:get, url).with(query: hash_including({})).to_return(status: 400, body: '{"code":400}')

    expect { client.scoreboard(ncaaf, date:) }.to raise_error(described_class::Error, /HTTP 400/)
  end

  it 'raises when the response has no events' do
    stub_request(:get, url).with(query: hash_including({})).to_return(body: { code: 400 }.to_json)

    expect { client.scoreboard(ncaaf, date:) }.to raise_error(described_class::Error, /No events/)
  end

  it 'raises on a broken body' do
    stub_request(:get, url).with(query: hash_including({})).to_return(body: '<html>')

    expect { client.scoreboard(ncaaf, date:) }.to raise_error(described_class::Error, /Invalid JSON/)
  end

  it 'raises on a timeout' do
    stub_request(:get, url).with(query: hash_including({})).to_timeout

    expect { client.scoreboard(ncaaf, date:) }.to raise_error(described_class::Error)
  end
end
