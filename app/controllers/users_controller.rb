class UsersController < ApplicationController
  def index
    @q = params[:q].to_s.strip
    users = User.where.not(id: current_user.id).order(created_at: :desc)
    users = users.where("nickname ILIKE ?", "%#{User.sanitize_sql_like(@q)}%") if @q.present?
    @users = users.limit(50)
    @following_ids = current_user.following.ids
  end

  def show
    @user = User.find(params[:id])
    @feed_items = @user.feed_items.recent.includes(:user, :dive, :reactions).limit(30)
    @weekly_seconds = @user.weekly_seconds
  end
end
