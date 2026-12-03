class UserAppsController < ApplicationController
  def create
    app = current_user.user_apps.build(name: params.dig(:user_app, :name).to_s.strip)
    if app.save
      redirect_to back_path, notice: "「#{app.name}」を観測対象に追加しました"
    else
      redirect_to back_path, alert: app.errors.full_messages.join("、")
    end
  end

  def update
    app = current_user.user_apps.find(params[:id])
    if app.update(name: params.dig(:user_app, :name).to_s.strip)
      redirect_to back_path, notice: "名前を変更しました（URLはそのままでOK）"
    else
      redirect_to back_path, alert: app.errors.full_messages.join("、")
    end
  end

  def destroy
    app = current_user.user_apps.find(params[:id])
    app.destroy
    redirect_to back_path, notice: "「#{app.name}」を観測対象から外しました。ショートカットのオートメーションも削除してください"
  end

  private

  def back_path
    path = params[:return_to].to_s
    path.start_with?("/") && !path.start_with?("//") ? path : mypage_path
  end
end
