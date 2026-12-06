# 自分の沈没に「ひとこと」を添える・変える・取り消す（ランキングの時間は変わらない）
class ExcusesController < ApplicationController
  before_action :set_dive

  def update
    kind = params[:kind].to_s
    return head :unprocessable_content unless NumaRules::EXCUSES.key?(kind)

    @dive.update!(excuse: kind)
    redirect_back fallback_location: timeline_path
  end

  def destroy
    @dive.update!(excuse: nil)
    redirect_back fallback_location: timeline_path
  end

  private

  # 他人の沈没は見つからない（404）ようにする
  def set_dive
    @dive = current_user.dives.find(params[:dive_id])
  end
end
