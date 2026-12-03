class PausesController < ApplicationController
  def create
    current_user.pause!
    redirect_to mypage_path, notice: "観測を停止しました（みんなにバレています）"
  end

  def destroy
    current_user.resume!
    redirect_to mypage_path, notice: "観測区域に戻りました"
  end
end
