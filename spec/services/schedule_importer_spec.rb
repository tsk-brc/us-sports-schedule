require 'rails_helper'

RSpec.describe ScheduleImporter do
  subject(:importer) { described_class.new(client:) }

  let(:client) { instance_double(Espn::Client) }
  let(:nfl) { League.find('nfl') }
  let(:date) { Date.new(2026, 12, 13) }
  let(:bengals) { espn_team(4, 'Cincinnati Bengals', 'CIN') }
  let(:chiefs) { espn_team(12, 'Kansas City Chiefs', 'KC') }
  let(:paycor) { espn_venue(3874, 'Paycor Stadium', 'city' => 'Cincinnati', 'state' => 'OH', 'country' => 'USA') }

  def respond_with(*events, league: nfl, on: date, group: nil)
    allow(client).to receive(:scoreboard).with(league, date: on, group:).and_return('events' => events)
  end

  it 'creates the game with its teams and venue' do
    respond_with(espn_event(id: 401, home: bengals, away: chiefs, venue: paycor))

    result = importer.import(nfl, date)

    expect(result).to have_attributes(league: 'nfl', date:, imported: 1, deleted: 0)
    game = Game.find_by!(league: 'nfl', external_id: '401')
    expect(game).to have_attributes(
      starts_at: Time.utc(2026, 12, 13, 18), local_date: date, source_date: date, status: 'scheduled',
      time_tbd: false, neutral_site: false, season_year: 2026, season_type: 2, home_score: nil, away_score: nil
    )
    expect(game.home_team).to have_attributes(name: 'Cincinnati Bengals', abbreviation: 'CIN', league: 'nfl')
    expect(game.away_team.name).to eq('Kansas City Chiefs')
    expect(game.venue).to have_attributes(name: 'Paycor Stadium', sport: 'football', state: 'OH',
                                          time_zone: 'America/New_York')
  end

  it 'updates the same game instead of adding another one' do
    respond_with(espn_event(id: 401, home: bengals, away: chiefs, venue: paycor))
    importer.import(nfl, date)
    respond_with(espn_event(id: 401, home: bengals, away: chiefs, venue: paycor, home_score: '24', away_score: '17',
                            status: { 'name' => 'STATUS_FINAL', 'state' => 'post', 'shortDetail' => 'Final' }))

    expect { importer.import(nfl, date) }.not_to change(Game, :count)
    expect(Game.sole).to have_attributes(status: 'final', status_detail: 'Final', home_score: 24, away_score: 17)
    expect(Team.count).to eq(2)
    expect(Venue.count).to eq(1)
  end

  it 'reads postponed games from the status name' do
    respond_with(espn_event(id: 401, home: bengals, away: chiefs, venue: paycor,
                            status: { 'name' => 'STATUS_POSTPONED', 'state' => 'post' }))

    importer.import(nfl, date)

    expect(Game.sole).to have_attributes(status: 'postponed', home_score: nil)
  end

  it 'deletes games of the same league and date that are no longer listed' do
    respond_with(espn_event(id: 401, home: bengals, away: chiefs, venue: paycor),
                 espn_event(id: 402, home: chiefs, away: bengals, venue: paycor))
    importer.import(nfl, date)
    other_date = create(:game, league: 'nfl', source_date: date + 1)
    other_league = create(:game, league: 'nba', source_date: date)
    respond_with(espn_event(id: 401, home: bengals, away: chiefs, venue: paycor))

    expect(importer.import(nfl, date).deleted).to eq(1)
    expect(Game.pluck(:external_id)).to contain_exactly('401', other_date.external_id, other_league.external_id)
  end

  it 'keeps the games when the request fails' do
    respond_with(espn_event(id: 401, home: bengals, away: chiefs, venue: paycor))
    importer.import(nfl, date)
    allow(client).to receive(:scoreboard).and_raise(Espn::Client::Error, 'HTTP 500')

    expect { importer.import(nfl, date) }.to raise_error(Espn::Client::Error)
    expect(Game.count).to eq(1)
  end

  it 'leaves the team empty while the opponent is TBD' do
    respond_with(espn_event(id: 401, home: bengals, away: espn_team(-2, 'TBD'), venue: paycor, neutral: true))

    importer.import(nfl, date)

    expect(Game.sole).to have_attributes(away_team: nil, neutral_site: true)
    expect(Team.pluck(:name)).to eq(['Cincinnati Bengals'])
  end

  it 'dates a game in the venue time zone' do
    sofi = espn_venue(1, 'SoFi Stadium', 'city' => 'Inglewood', 'state' => 'CA')
    respond_with(espn_event(id: 401, home: bengals, away: chiefs, venue: sofi, date: '2026-12-14T04:15Z'))

    importer.import(nfl, date)

    expect(Game.sole.local_date).to eq(Date.new(2026, 12, 13))
  end

  it 'dates a game with a TBD time in Eastern time, which ESPN uses for the placeholder' do
    sofi = espn_venue(1, 'SoFi Stadium', 'city' => 'Inglewood', 'state' => 'CA')
    respond_with(espn_event(id: 401, home: bengals, away: chiefs, venue: sofi, date: '2027-01-03T05:00Z',
                            time_valid: false), on: Date.new(2027, 1, 3))

    importer.import(nfl, Date.new(2027, 1, 3))

    expect(Game.sole).to have_attributes(time_tbd: true, local_date: Date.new(2027, 1, 3))
  end

  it 'gives the additional states to teams named after another state' do
    giants = espn_team(19, 'New York Giants', 'NYG')
    metlife = espn_venue(3839, 'MetLife Stadium', 'city' => 'East Rutherford', 'state' => 'NJ')
    respond_with(espn_event(id: 401, home: giants, away: chiefs, venue: metlife))

    importer.import(nfl, date)

    expect(Team.find_by!(external_id: '19').additional_states).to eq(%w[NY])
  end

  it 'fixes the address of venues that ESPN lists without a state' do
    mls = League.find('mls')
    yankee = espn_venue(4896, 'Yankee Stadium', 'city' => 'New York City', 'country' => 'USA')
    respond_with(espn_event(id: 601, home: espn_team(17_606, 'New York City FC'), away: espn_team(1, 'Austin FC'),
                            venue: yankee), league: mls)

    importer.import(mls, date)

    expect(Venue.sole).to have_attributes(city: 'Bronx', state: 'NY')
  end

  it 'treats the playoff rounds of soccer leagues as the postseason' do
    mls = League.find('mls')
    stadium = espn_venue(1, 'Stadium', 'city' => 'Austin', 'state' => 'TX')
    teams = { home: espn_team(1, 'Austin FC'), away: espn_team(2, 'LA Galaxy'), venue: stadium }
    regular = espn_event(id: 601, **teams, season_type: 13_846, season_slug: 'regular-season')
    playoff = espn_event(id: 602, **teams, season_type: 13_839, season_slug: 'eastern-conference-playoffs---round-one')
    respond_with(regular, playoff, league: mls)

    importer.import(mls, date)

    expect(Game.order(:external_id).pluck(:season_type)).to eq([2, 3])
  end

  it 'warns about US venues without a state' do
    allow(Rails.logger).to receive(:warn)
    broken = espn_venue(9999, 'Somewhere Field', 'city' => 'Somewhere Field', 'country' => 'USA')
    respond_with(espn_event(id: 401, home: bengals, away: chiefs, venue: broken))

    importer.import(nfl, date)

    expect(Rails.logger).to have_received(:warn).with(/No state for football venue 9999 Somewhere Field/)
  end

  it 'merges the groups of a league and skips games listed in both' do
    ncaaf = League.find('ncaaf')
    fbs_vs_fcs = espn_event(id: 501, home: espn_team(333, 'Alabama Crimson Tide'), away: espn_team(2, 'Auburn Tigers'),
                            venue: espn_venue(2, 'Bryant-Denny Stadium', 'city' => 'Tuscaloosa', 'state' => 'AL'))
    fcs = espn_event(id: 502, home: espn_team(3, 'Montana Grizzlies'), away: espn_team(4, 'Idaho Vandals'),
                     venue: espn_venue(3, 'Washington-Grizzly Stadium', 'city' => 'Missoula', 'state' => 'MT'))
    respond_with(fbs_vs_fcs, league: ncaaf, group: '80')
    respond_with(fbs_vs_fcs, fcs, league: ncaaf, group: '81')

    expect(importer.import(ncaaf, date).imported).to eq(2)
    expect(Game.where(league: 'ncaaf').count).to eq(2)
  end
end
