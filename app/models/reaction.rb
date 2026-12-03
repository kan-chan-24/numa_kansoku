class Reaction < ApplicationRecord
  belongs_to :user
  belongs_to :feed_item

  validates :kind, inclusion: { in: NumaRules::STAMPS.keys }
  validates :kind, uniqueness: { scope: [:feed_item_id, :user_id] }
end
