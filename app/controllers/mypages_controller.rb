class MypagesController < ApplicationController
  def show
    @user = current_user
  end

  def update
    if current_user.update(params.require(:user).permit(:nickname, :icon))
      redirect_to mypage_path, notice: "プロフィールを更新しました"
    else
      @user = current_user
      render :show, status: :unprocessable_entity
    end
  end
end
