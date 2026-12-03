class TimelinesController < ApplicationController
  def index
    Dive.expire_stale!
    @tab = params[:tab] == "friends" ? "friends" : "all"
    items = FeedItem.recent.includes(:user, :dive, :reactions).limit(50)
    items = items.where(user_id: current_user.following.ids + [current_user.id]) if @tab == "friends"
    @feed_items = items
    @top = WeeklyRanking.new.rows(limit: 1).first
  end
end
