class RankingsController < ApplicationController
  def index
    Dive.expire_stale!
    @tab = params[:tab] == "friends" ? "friends" : "all"
    user_ids = @tab == "friends" ? current_user.following.ids + [current_user.id] : nil
    @rows = WeeklyRanking.new(user_ids: user_ids).rows
  end
end
