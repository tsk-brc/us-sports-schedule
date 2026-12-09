module Api
  class StatesController < ApplicationController
    def index
      states = UsState.all.sort_by(&:name).map { |state| { code: state.code, name: state.name } }
      render json: { states:, last_updated_at: Game.maximum(:updated_at)&.iso8601 }
    end

    def show
      state = UsState.find(params.expect(:id))
      return render json: { error: 'Not Found' }, status: :not_found if state.nil?

      schedule = StateSchedule.new(state:, params: params.permit(:scope, :team, :from, :to, leagues: []))
      render json: StateScheduleSerializer.new(schedule).as_json
    end
  end
end
