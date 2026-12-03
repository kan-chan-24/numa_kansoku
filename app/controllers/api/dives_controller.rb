# iPhoneのショートカットから「開いた」「閉じた」を受け取る
class Api::DivesController < ActionController::API
  before_action :set_user
  before_action :set_user_app

  def start
    result = Dive.start!(@user, @user_app)
    render plain: result == :paused ? "観測停止中です" : "沈没を検知しました"
  end

  def finish
    result = Dive.finish!(@user, @user_app)
    message = {
      paused: "観測停止中です",
      not_found: "開いた記録がありません",
      too_short: "5分未満なので記録しません",
      surfaced: "浮上を確認。沈没が公開されました",
      unmeasurable: "【観測限界】3時間が経過しました。これ以上の深さは計測できません。"
    }[result]
    render plain: message
  end

  private

  def set_user
    @user = User.find_by(token: params[:token].to_s) if params[:token].present?
    return render(plain: "トークンが無効です", status: :not_found) unless @user

    @user.update_column(:last_ping_at, Time.current)
  end

  def set_user_app
    @user_app = @user.user_apps.find_by(app_key: params[:app].to_s)
    render plain: "このアプリは観測対象に登録されていません", status: :not_found unless @user_app
  end
end
