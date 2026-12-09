class StatesController < ApplicationController
  def index
    state = UsState.find(params.expect(:state)) if params[:state].present?
    return redirect_to state_path(state) if state

    @states = UsState.all.sort_by(&:name)
  end

  def show
    state = UsState.find(params.expect(:id))
    raise ActionController::RoutingError, 'Not Found' if state.nil?

    @schedule = StateSchedule.new(state:, params: params.permit(:scope, :team, :from, :to, leagues: []))
  end
end
