module Espn
  module SeasonType
    STANDARD = (1..4)
    # MLSとNWSLは、プレーオフのラウンドごとに独自のtype（13839など）を返す。
    # slugはラウンド名（eastern-conference-playoffs---round-oneなど）なので、ここに無いslugはプレーオフとして扱う
    BY_SLUG = { 'preseason' => 1, 'regular-season' => 2 }.freeze
    POSTSEASON = 3

    def self.normalize(season)
      type = season['type']
      return type if type.nil? || STANDARD.cover?(type)

      BY_SLUG.fetch(season['slug'], POSTSEASON)
    end
  end
end
