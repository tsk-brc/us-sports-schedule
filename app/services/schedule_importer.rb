class ScheduleImporter
  Result = Data.define(:league, :date, :imported, :deleted)

  STATUS_NAMES = {
    'STATUS_POSTPONED' => 'postponed',
    'STATUS_CANCELED' => 'canceled',
    'STATUS_CANCELLED' => 'canceled',
    'STATUS_SUSPENDED' => 'suspended'
  }.freeze
  STATUS_STATES = { 'pre' => 'scheduled', 'in' => 'in_progress', 'post' => 'final' }.freeze

  # ESPNの住所に州が入っていない会場。州が無いと、その会場の試合もホームのチームも州の画面に出ない。
  # 州の無い米国の会場はログに警告が出るので、そのときはここに足す。キーは[競技, ESPNの会場ID]
  VENUE_ADDRESSES = {
    # Yankee Stadium（NYCFC）
    %w[soccer 4896] => { 'city' => 'Bronx', 'state' => 'NY', 'country' => 'USA' },
    # Toyota Stadium（FC Dallas）
    %w[soccer 7474] => { 'city' => 'Frisco', 'state' => 'TX', 'country' => 'USA' },
    # Centennial Stadium（Denver Summit FC）
    %w[soccer 11017] => { 'city' => 'Centennial', 'state' => 'CO', 'country' => 'USA' },
    # Northwestern Medicine Field at Martin Stadium（Chicago Stars FC）
    %w[soccer 10469] => { 'city' => 'Evanston', 'state' => 'IL', 'country' => 'USA' }
  }.freeze

  def initialize(client: Espn::Client.new)
    @client = client
  end

  # ESPNの1日分（dates=YYYYMMDD）を取り込み、その日に載らなくなった試合を消す
  def import(league, date)
    events = fetch_events(league, date)
    @teams = {}
    @venues = {}

    Game.transaction do
      ids = events.filter_map { import_event(league, date, it)&.external_id }
      deleted = Game.where(league: league.key, source_date: date).where.not(external_id: ids).delete_all
      Result.new(league: league.key, date:, imported: ids.size, deleted:)
    end
  end

  private

  # FBSとFCSの対戦は両方のgroupsに載るので、IDで重複を除く
  def fetch_events(league, date)
    groups = league.espn_groups.presence || [nil]
    groups.flat_map { @client.scoreboard(league, date:, group: it)['events'] }.uniq { it['id'] }
  end

  def import_event(league, date, event)
    competition = event['competitions']&.first
    return if competition.nil?

    competitors = competition['competitors'].to_a.index_by { it['homeAway'] }
    venue = find_venue(league, competition['venue'])
    game = Game.find_or_initialize_by(league: league.key, external_id: event['id'])
    game.update!(
      **schedule_attributes(event, competition, venue),
      **result_attributes(event, competitors),
      source_date: date,
      venue:,
      home_team: find_team(league, competitors.dig('home', 'team')),
      away_team: find_team(league, competitors.dig('away', 'team'))
    )
    game
  end

  def schedule_attributes(event, competition, venue)
    starts_at = Time.find_zone('UTC').parse(event['date'])
    time_tbd = competition['timeValid'] == false
    # 時刻未定の試合は、東部時間のその日の0時が入っている。会場の時刻に直すと、西部では前日になってしまう
    date_zone = time_tbd || venue.nil? ? VenueLocation::DEFAULT_TIME_ZONE : venue.time_zone
    {
      starts_at:, time_tbd:, local_date: starts_at.in_time_zone(date_zone).to_date,
      season_year: event.dig('season', 'year'), season_type: Espn::SeasonType.normalize(event['season'] || {}),
      neutral_site: competition['neutralSite'] == true
    }
  end

  def result_attributes(event, competitors)
    type = event.dig('status', 'type') || {}
    status = STATUS_NAMES[type['name']] || STATUS_STATES.fetch(type['state'], 'scheduled')
    scored = %w[in_progress final].include?(status)
    {
      status:,
      status_detail: type['shortDetail'],
      home_score: (score(competitors['home']) if scored),
      away_score: (score(competitors['away']) if scored)
    }
  end

  def score(competitor)
    Integer(competitor&.dig('score').to_s, exception: false)
  end

  # 対戦相手が未定の試合では、チームIDが負の値（TBD）で入っている
  def find_team(league, data)
    return if data.nil? || data['id'].to_i <= 0

    @teams[data['id']] ||= Team.find_or_initialize_by(league: league.key, external_id: data['id']).tap do |team|
      team.update!(
        name: data['displayName'],
        short_name: data['shortDisplayName'],
        abbreviation: data['abbreviation'],
        logo_url: data['logo'],
        additional_states: Team.additional_states_for(league.key, data['id'])
      )
    end
  end

  # ESPNの会場IDが競技をまたいで一意かは確かめていないので、競技ごとに分けて持つ
  def find_venue(league, data)
    return if data.nil? || data['id'].blank? || data['fullName'].blank?

    @venues[data['id']] ||= Venue.find_or_initialize_by(sport: league.sport, external_id: data['id']).tap do |venue|
      location = VenueLocation.from_espn(VENUE_ADDRESSES.fetch([league.sport, data['id']], data['address']))
      warn_missing_state(league, data, location)
      venue.update!(name: data['fullName'], **location.to_h)
    end
  end

  def warn_missing_state(league, data, location)
    return unless location.country == 'USA' && location.state.nil?

    Rails.logger.warn(
      "[ScheduleImporter] No state for #{league.sport} venue #{data['id']} #{data['fullName']}: #{data['address']}"
    )
  end
end
