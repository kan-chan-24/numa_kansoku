class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_secure_token :token

  has_many :user_apps, dependent: :destroy
  has_many :dives, dependent: :destroy
  has_many :feed_items, dependent: :destroy
  has_many :reactions, dependent: :destroy
  has_many :push_subscriptions, dependent: :destroy

  has_many :active_follows, class_name: "Follow", foreign_key: :follower_id, dependent: :destroy
  has_many :passive_follows, class_name: "Follow", foreign_key: :followed_id, dependent: :destroy
  has_many :following, through: :active_follows, source: :followed
  has_many :followers, through: :passive_follows, source: :follower

  validates :nickname, presence: true, length: { maximum: 20 }
  validates :icon, inclusion: { in: NumaRules::ICONS }

  def apps
    user_apps.order(:created_at)
  end

  def following?(other)
    active_follows.exists?(followed_id: other.id)
  end

  def tutorial_done?
    tutorial_completed_at.present?
  end

  def pause!
    return if paused?

    transaction do
      dives.diving.destroy_all
      update!(paused: true)
      feed_items.create!(kind: :paused)
    end
  end

  def resume!
    return unless paused?

    transaction do
      update!(paused: false)
      feed_items.create!(kind: :resumed)
    end
  end

  # 今週の沈没時間（秒）
  def weekly_seconds
    dives.published.this_week.sum(:duration_seconds)
  end
end
