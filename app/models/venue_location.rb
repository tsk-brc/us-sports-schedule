VenueLocation = Data.define(:city, :state, :country, :time_zone)

class VenueLocation
  # 国も時差も分からない会場では、アメリカのスポーツ中継で標準の東部時間で表示する
  DEFAULT_TIME_ZONE = 'America/New_York'.freeze

  # 州の中でタイムゾーンが分かれるので、州の既定と違う市を挙げる。
  # NCAAのDivision IIやマイナーリーグを足すときは、新しく出てくる会場の市がここに要るか確かめる
  CITY_TIME_ZONES = {
    'TX' => { 'El Paso' => 'America/Denver' },
    'TN' => ['Knoxville', 'Chattanooga', 'Johnson City', 'Bristol', 'Kingsport'].index_with('America/New_York'),
    'KY' => ['Bowling Green', 'Murray', 'Paducah', 'Owensboro', 'Hopkinsville'].index_with('America/Chicago'),
    'IN' => %w[Evansville Gary Hammond Valparaiso Merrillville].index_with('America/Chicago'),
    'FL' => ['Pensacola', 'Panama City', 'Destin'].index_with('America/Chicago'),
    'ID' => ['Moscow', 'Lewiston', "Coeur d'Alene"].index_with('America/Los_Angeles'),
    'SD' => ['Rapid City', 'Spearfish'].index_with('America/Denver')
  }.freeze

  CANADIAN_PROVINCES = {
    'ON' => ['Ontario', 'America/Toronto'],
    'QC' => ['Quebec', 'America/Toronto'],
    'BC' => ['British Columbia', 'America/Vancouver'],
    'AB' => ['Alberta', 'America/Edmonton'],
    'MB' => ['Manitoba', 'America/Winnipeg'],
    'SK' => ['Saskatchewan', 'America/Regina'],
    'NS' => ['Nova Scotia', 'America/Halifax'],
    'NB' => ['New Brunswick', 'America/Moncton'],
    'NL' => ['Newfoundland and Labrador', 'America/St_Johns'],
    'PE' => ['Prince Edward Island', 'America/Halifax']
  }.freeze

  # 州ではないので州の検索には出さず、国として扱う
  US_TERRITORIES = {
    'PR' => ['Puerto Rico', 'America/Puerto_Rico'],
    'VI' => ['U.S. Virgin Islands', 'America/St_Thomas']
  }.freeze

  # NFLの海外開催や、NCAA Basketballのシーズン序盤の大会が開かれる国
  COUNTRY_TIME_ZONES = {
    'England' => 'Europe/London',
    'United Kingdom' => 'Europe/London',
    'Scotland' => 'Europe/London',
    'Ireland' => 'Europe/Dublin',
    'Germany' => 'Europe/Berlin',
    'France' => 'Europe/Paris',
    'Spain' => 'Europe/Madrid',
    'Italy' => 'Europe/Rome',
    'Sweden' => 'Europe/Stockholm',
    'Finland' => 'Europe/Helsinki',
    'Czech Republic' => 'Europe/Prague',
    'Czechia' => 'Europe/Prague',
    'Mexico' => 'America/Mexico_City',
    'Brazil' => 'America/Sao_Paulo',
    'Australia' => 'Australia/Sydney',
    'Japan' => 'Asia/Tokyo',
    'South Korea' => 'Asia/Seoul',
    'Bahamas' => 'America/Nassau',
    'Cayman Islands' => 'America/Cayman',
    'Jamaica' => 'America/Jamaica',
    'Dominican Republic' => 'America/Santo_Domingo'
  }.freeze

  US_COUNTRY_NAMES = ['USA', 'US', 'United States', 'United States of America'].freeze

  # ESPNの住所は、州を"OH"・"Maryland"のどちらでも返し、サッカーでは州を"Houston, Texas"のように市に含めて返す
  def self.from_espn(address)
    address ||= {}
    city = address['city'].to_s.strip.presence
    region = address['state'].to_s.strip.presence
    city, region = city.split(/,\s*/, 2) if region.nil? && city&.include?(',')

    build(city:, region:, country: address['country'].to_s.strip.presence)
  end

  def self.build(city:, region:, country:)
    if (state = UsState.lookup(region)) && (country.nil? || US_COUNTRY_NAMES.include?(country))
      return new(city:, state: state.code, country: 'USA', time_zone: us_time_zone(state, city))
    end

    if (province = find_region(CANADIAN_PROVINCES, region))
      return new(city:, state: nil, country: 'Canada', time_zone: province.last)
    end

    if (territory = find_region(US_TERRITORIES, region))
      return new(city:, state: nil, country: territory.first, time_zone: territory.last)
    end

    new(city:, state: nil, country:, time_zone: COUNTRY_TIME_ZONES.fetch(country, DEFAULT_TIME_ZONE))
  end

  def self.us_time_zone(state, city)
    CITY_TIME_ZONES.dig(state.code, city) || state.time_zone
  end

  def self.find_region(table, region)
    return if region.nil?

    table[region.upcase] || table.values.find { |name, _| name.casecmp?(region) }
  end
  private_class_method :build, :us_time_zone, :find_region

  def display
    [city, state || country].compact.join(', ')
  end
end
