class SyncSchedulesJob < ApplicationJob
  class SyncError < StandardError; end

  queue_as :default

  # 毎時と毎日の取り込みが重なると、同じ試合を同時に作ろうとして一意制約に当たる。
  # durationは毎日の取り込みにかかる時間より長くしておく。取り込む日数やリーグを増やしたら確かめる
  limits_concurrency to: 1, key: 'sync_schedules', duration: 1.hour

  # 非公式APIに短い間隔でリクエストを続けないよう、1日分ごとに待つ
  class_attribute :request_interval, default: 0.5

  # ESPNの日付は東部時間の1日なので、今日も東部時間で数える
  def perform(days_back = 1, days_ahead = 2, leagues: League.keys)
    today = Time.find_zone(VenueLocation::DEFAULT_TIME_ZONE).today
    importer = ScheduleImporter.new
    failures = []

    League.by_keys(leagues).each do |league|
      ((today - days_back)..(today + days_ahead)).each do |date|
        import(importer, league, date, failures)
      end
    end

    Team.refresh_home_locations!
    raise SyncError, "Failed to sync: #{failures.join('; ')}" if failures.any?
  end

  private

  # 1日分の失敗で残りを止めないよう、失敗はまとめて最後に投げる
  def import(importer, league, date, failures)
    result = importer.import(league, date)
    Rails.logger.info(
      "[SyncSchedulesJob] #{result.league} #{date}: imported=#{result.imported} deleted=#{result.deleted}"
    )
  rescue StandardError => e
    failures << "#{league.key} #{date}: #{e.message}"
    Rails.logger.error("[SyncSchedulesJob] #{league.key} #{date}: #{e.class} #{e.message}")
  ensure
    sleep(request_interval) if request_interval.positive?
  end
end
