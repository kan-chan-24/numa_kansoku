# ユーザーが自由に名前をつけて登録する「観測するアプリ」
class UserApp < ApplicationRecord
  belongs_to :user

  before_validation :assign_key, on: :create
  before_destroy :discard_diving

  validates :name, presence: true, length: { maximum: 15 }, uniqueness: { scope: :user_id }
  validates :app_key, presence: true, uniqueness: true
  validate :within_limit, on: :create

  private

  # 専用URLに入れるランダムな記号（名前を変えてもURLはそのまま）
  def assign_key
    self.app_key ||= SecureRandom.alphanumeric(10)
  end

  # 削除したアプリの「沈没中」が計測不能にならないよう消しておく
  def discard_diving
    user.dives.diving.where(app_key: app_key).destroy_all
  end

  def within_limit
    errors.add(:base, "登録できるアプリは#{NumaRules::MAX_APPS}つまでです") if user && user.user_apps.count >= NumaRules::MAX_APPS
  end
end
