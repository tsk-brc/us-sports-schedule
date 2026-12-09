namespace :schedules do
  desc 'Import schedules from ESPN now (DAYS_BACK=1 DAYS_AHEAD=60)'
  task sync: :environment do
    days_back = Integer(ENV.fetch('DAYS_BACK', 1))
    days_ahead = Integer(ENV.fetch('DAYS_AHEAD', 60))
    SyncSchedulesJob.perform_now(days_back, days_ahead)
  end
end
