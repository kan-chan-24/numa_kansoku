# 今週（月曜0時〜）の沈没時間ランキング
class WeeklyRanking
  Row = Struct.new(:rank, :user, :seconds, :unmeasurable_count, keyword_init: true)

  def initialize(user_ids: nil)
    @user_ids = user_ids
  end

  def rows(limit: 20)
    dives = Dive.published.this_week
    dives = dives.where(user_id: @user_ids) if @user_ids
    sums = dives.group(:user_id).sum(:duration_seconds)
    unmeasurables = dives.unmeasurable.group(:user_id).count
    users = User.where(id: sums.keys).index_by(&:id)

    sums.sort_by { |_, sec| -sec }.first(limit).each_with_index.map do |(user_id, sec), i|
      Row.new(rank: i + 1, user: users[user_id], seconds: sec, unmeasurable_count: unmeasurables[user_id].to_i)
    end
  end

  def self.week_range_label
    from = Time.current.beginning_of_week
    to = from.end_of_week
    "#{from.month}/#{from.day}（月）〜#{to.month}/#{to.day}（日）"
  end
end
