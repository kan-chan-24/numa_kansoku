# 1回の「沈没」（アプリを開いてから閉じるまで）
class Dive < ApplicationRecord
  belongs_to :user
  has_one :feed_item, dependent: :destroy

  enum :status, { diving: 0, surfaced: 1, unmeasurable: 2 }

  validates :app_key, :app_name, presence: true
  validates :started_at, presence: true
  validates :excuse, inclusion: { in: NumaRules::EXCUSES.keys }, allow_nil: true

  def excuse_label
    NumaRules::EXCUSES[excuse]
  end

  scope :published, -> { where(status: [:surfaced, :unmeasurable]) }
  scope :this_week, -> { where(started_at: Time.current.beginning_of_week..) }

  # ショートカットから「開いた」が届いたとき
  def self.start!(user, user_app, at: Time.current)
    return :paused if user.paused?

    user.dives.diving.where(app_key: user_app.app_key).find_each do |old|
      old.stale?(at) ? old.mark_unmeasurable! : old.destroy
    end
    user.dives.create!(app_key: user_app.app_key, app_name: user_app.name, started_at: at)
    :started
  end

  # ショートカットから「閉じた」が届いたとき
  def self.finish!(user, user_app, at: Time.current)
    return :paused if user.paused?

    dive = user.dives.diving.where(app_key: user_app.app_key).order(started_at: :desc).first
    return :not_found unless dive

    dive.surface!(at)
  end

  # 3時間たっても閉じていない沈没を「計測不能」にする
  def self.expire_stale!(now: Time.current)
    diving.where(started_at: ..(now - NumaRules::LIMIT_SECONDS)).find_each(&:mark_unmeasurable!)
  end

  def stale?(now = Time.current)
    diving? && now - started_at >= NumaRules::LIMIT_SECONDS
  end

  def surface!(at)
    seconds = (at - started_at).to_i
    return mark_unmeasurable! if seconds >= NumaRules::LIMIT_SECONDS

    if seconds < NumaRules::MIN_SECONDS
      destroy
      return :too_short
    end

    transaction do
      update!(status: :surfaced, ended_at: at, duration_seconds: seconds,
              conversion_text: NumaRules.random_conversion(seconds))
      create_feed_item!(user: user, kind: :dive)
    end
    PushNotifyJob.perform_later(user.id, "沈没が公開されました",
                                notification_body, "/")
    :surfaced
  end

  def mark_unmeasurable!
    transaction do
      update!(status: :unmeasurable,
              ended_at: started_at + NumaRules::LIMIT_SECONDS,
              duration_seconds: NumaRules::LIMIT_SECONDS,
              conversion_text: NumaRules.random_conversion(NumaRules::LIMIT_SECONDS))
      create_feed_item!(user: user, kind: :dive)
    end
    PushNotifyJob.perform_later(user.id, "【観測限界】",
                                "3時間が経過しました。これ以上の深さは計測できません。", "/")
    :unmeasurable
  end

  # 通知の本文（称号なし）：「インスタ 32分 この時間で、洗濯機が1回まわせた」
  def notification_body
    body = "#{app_name} #{duration_label} この時間で、#{conversion_text}"
    body += "\n浮上し忘れていませんか？次からは、アプリから離れてから画面を消してください。" if duration_seconds.to_i >= 3600
    body
  end

  def title
    NumaRules.title_for(duration_seconds.to_i, unmeasurable: unmeasurable?).first
  end

  def depth
    NumaRules.title_for(duration_seconds.to_i, unmeasurable: unmeasurable?).last
  end

  def duration_label
    unmeasurable? ? "3時間以上" : NumaRules.format_minutes(duration_seconds.to_i)
  end
end
