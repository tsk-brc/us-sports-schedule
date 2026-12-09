module ApplicationHelper
  def last_synced_at
    Game.maximum(:updated_at)
  end
end
