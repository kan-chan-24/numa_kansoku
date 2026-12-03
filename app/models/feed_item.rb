# タイムラインに流れる1件（沈没報告・観測拒否・復帰）
class FeedItem < ApplicationRecord
  belongs_to :user
  belongs_to :dive, optional: true
  has_many :reactions, dependent: :destroy

  enum :kind, { dive: 0, paused: 1, resumed: 2 }

  scope :recent, -> { order(created_at: :desc) }

  def reaction_counts
    reactions.group_by(&:kind).transform_values(&:size)
  end

  def reacted_by?(user, kind)
    reactions.any? { |r| r.user_id == user.id && r.kind == kind }
  end
end
