# 外部Cron（cron-job.orgなど）から定期的に呼ぶ。3時間たった沈没を計測不能にする
class CronController < ActionController::API
  def expire
    secret = ENV["CRON_SECRET"].to_s
    unless secret.present? && ActiveSupport::SecurityUtils.secure_compare(params[:secret].to_s, secret)
      return head :unauthorized
    end

    Dive.expire_stale!
    head :ok
  end
end
