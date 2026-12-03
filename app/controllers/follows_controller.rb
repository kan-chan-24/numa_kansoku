class FollowsController < ApplicationController
  def create
    user = User.find(params[:user_id])
    current_user.active_follows.find_or_create_by!(followed: user) unless user == current_user
    redirect_back fallback_location: user_path(user), notice: "#{user.nickname}さんをフォローしました"
  end

  def destroy
    user = User.find(params[:user_id])
    current_user.active_follows.where(followed: user).destroy_all
    redirect_back fallback_location: user_path(user), notice: "フォローをやめました"
  end
end
