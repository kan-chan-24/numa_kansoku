# ショートカットなしで動作を試すためのテスト用ボタン
class TestPingsController < ApplicationController
  before_action :require_test_tools, only: :fake
  before_action :set_user_app

  def start
    current_user.update_column(:last_ping_at, Time.current)
    result = Dive.start!(current_user, @user_app)
    redirect_back fallback_location: mypage_path, notice: result == :paused ? "観測停止中です" : "「開いた」を送信しました"
  end

  def finish
    current_user.update_column(:last_ping_at, Time.current)
    result = Dive.finish!(current_user, @user_app)
    notice = { not_found: "先に「開いた」を送ってください", too_short: "5分未満なので記録しませんでした",
               surfaced: "沈没が公開されました", unmeasurable: "【観測限界】", paused: "観測停止中です" }[result]
    redirect_back fallback_location: mypage_path, notice: notice
  end

  # 開発用：○分沈んだことにする
  def fake
    minutes = params[:minutes].to_i.clamp(1, 240)
    now = Time.current
    Dive.start!(current_user, @user_app, at: now - minutes.minutes)
    Dive.finish!(current_user, @user_app, at: now)
    redirect_to timeline_path, notice: "#{minutes}分沈んだことにしました"
  end

  private

  def set_user_app
    @user_app = current_user.user_apps.find_by(id: params[:user_app_id]) || current_user.apps.first
    redirect_back fallback_location: mypage_path, alert: "先に観測するアプリを登録してください" unless @user_app
  end

  def require_test_tools
    head :not_found unless test_tools_enabled?
  end
end
