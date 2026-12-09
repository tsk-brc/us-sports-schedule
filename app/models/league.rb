League = Data.define(:key, :name, :short_name, :level, :sport, :espn_path, :espn_groups)

class League
  # ESPNのgroupsで、NCAAをDivision Iに絞る。80はFBS、81はFCS、50はDivision IのBasketball
  ALL = [
    new('nfl', 'NFL', 'NFL', :pro, 'football', 'football/nfl', []),
    new('mlb', 'MLB', 'MLB', :pro, 'baseball', 'baseball/mlb', []),
    new('nba', 'NBA', 'NBA', :pro, 'basketball', 'basketball/nba', []),
    new('nhl', 'NHL', 'NHL', :pro, 'hockey', 'hockey/nhl', []),
    new('mls', 'MLS', 'MLS', :pro, 'soccer', 'soccer/usa.1', []),
    new('wnba', 'WNBA', 'WNBA', :pro, 'basketball', 'basketball/wnba', []),
    new('nwsl', 'NWSL', 'NWSL', :pro, 'soccer', 'soccer/usa.nwsl', []),
    new('ncaaf', 'College Football', 'NCAAF', :ncaa, 'football', 'football/college-football', %w[80 81]),
    new('ncaam', "Men's College Basketball", 'NCAAM', :ncaa, 'basketball', 'basketball/mens-college-basketball',
        %w[50]),
    new('ncaaw', "Women's College Basketball", 'NCAAW', :ncaa, 'basketball', 'basketball/womens-college-basketball',
        %w[50])
  ].freeze

  BY_KEY = ALL.index_by(&:key).freeze

  def self.all = ALL

  def self.keys = BY_KEY.keys

  def self.find(key) = BY_KEY.fetch(key.to_s)

  def self.by_keys(keys) = keys.map { find(it) }
end
