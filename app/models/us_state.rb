UsState = Data.define(:code, :name, :time_zone)

class UsState
  # D.C.は州ではないが、Nationals・Capitalsなどの本拠地なので州と同じく検索できるようにする
  ALL = [
    new('AL', 'Alabama', 'America/Chicago'),
    new('AK', 'Alaska', 'America/Anchorage'),
    new('AZ', 'Arizona', 'America/Phoenix'),
    new('AR', 'Arkansas', 'America/Chicago'),
    new('CA', 'California', 'America/Los_Angeles'),
    new('CO', 'Colorado', 'America/Denver'),
    new('CT', 'Connecticut', 'America/New_York'),
    new('DE', 'Delaware', 'America/New_York'),
    new('DC', 'District of Columbia', 'America/New_York'),
    new('FL', 'Florida', 'America/New_York'),
    new('GA', 'Georgia', 'America/New_York'),
    new('HI', 'Hawaii', 'Pacific/Honolulu'),
    new('ID', 'Idaho', 'America/Boise'),
    new('IL', 'Illinois', 'America/Chicago'),
    new('IN', 'Indiana', 'America/Indiana/Indianapolis'),
    new('IA', 'Iowa', 'America/Chicago'),
    new('KS', 'Kansas', 'America/Chicago'),
    new('KY', 'Kentucky', 'America/New_York'),
    new('LA', 'Louisiana', 'America/Chicago'),
    new('ME', 'Maine', 'America/New_York'),
    new('MD', 'Maryland', 'America/New_York'),
    new('MA', 'Massachusetts', 'America/New_York'),
    new('MI', 'Michigan', 'America/Detroit'),
    new('MN', 'Minnesota', 'America/Chicago'),
    new('MS', 'Mississippi', 'America/Chicago'),
    new('MO', 'Missouri', 'America/Chicago'),
    new('MT', 'Montana', 'America/Denver'),
    new('NE', 'Nebraska', 'America/Chicago'),
    new('NV', 'Nevada', 'America/Los_Angeles'),
    new('NH', 'New Hampshire', 'America/New_York'),
    new('NJ', 'New Jersey', 'America/New_York'),
    new('NM', 'New Mexico', 'America/Denver'),
    new('NY', 'New York', 'America/New_York'),
    new('NC', 'North Carolina', 'America/New_York'),
    new('ND', 'North Dakota', 'America/Chicago'),
    new('OH', 'Ohio', 'America/New_York'),
    new('OK', 'Oklahoma', 'America/Chicago'),
    new('OR', 'Oregon', 'America/Los_Angeles'),
    new('PA', 'Pennsylvania', 'America/New_York'),
    new('RI', 'Rhode Island', 'America/New_York'),
    new('SC', 'South Carolina', 'America/New_York'),
    new('SD', 'South Dakota', 'America/Chicago'),
    new('TN', 'Tennessee', 'America/Chicago'),
    new('TX', 'Texas', 'America/Chicago'),
    new('UT', 'Utah', 'America/Denver'),
    new('VT', 'Vermont', 'America/New_York'),
    new('VA', 'Virginia', 'America/New_York'),
    new('WA', 'Washington', 'America/Los_Angeles'),
    new('WV', 'West Virginia', 'America/New_York'),
    new('WI', 'Wisconsin', 'America/Chicago'),
    new('WY', 'Wyoming', 'America/Denver')
  ].freeze

  BY_CODE = ALL.index_by(&:code).freeze
  BY_NAME = ALL.index_by { it.name.downcase }.freeze

  def self.all = ALL

  def self.find(code) = BY_CODE[code.to_s.upcase]

  # コード（"OH"）と州名（"Ohio"）のどちらでも引く。ESPNはリーグによって書き方が違う
  def self.lookup(value)
    text = value.to_s.strip
    return if text.empty?

    BY_CODE[text.upcase] || BY_NAME[text.downcase]
  end

  def to_param = code.downcase
end
