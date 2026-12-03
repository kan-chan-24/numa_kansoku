# 画面確認用のサンプルデータ（開発環境用）
# 実行: bin/rails db:seed  （ログイン: demo@example.com / password）
return if Rails.env.production?

puts "サンプルデータを作成します..."
Reaction.delete_all
FeedItem.delete_all
Dive.delete_all
Follow.delete_all
UserApp.delete_all
PushSubscription.delete_all
User.delete_all

people = [
  ["demo@example.com", "デモ観測員", "🐸"],
  ["tako@example.com", "たこ", "🐙"],
  ["same@example.com", "さめ太郎", "🦈"],
  ["kurage@example.com", "くらげ", "🪼"],
  ["kame@example.com", "かめ", "🐢"],
  ["rakko@example.com", "らっこ", "🦦"]
].map do |email, nickname, icon|
  icon = NumaRules::ICONS.include?(icon) ? icon : NumaRules::ICONS.sample
  User.create!(email: email, password: "password", nickname: nickname, icon: icon,
               tutorial_completed_at: Time.current)
end
demo = people.first

people.each do |u|
  ["動画アプリ", "SNS", "漫画アプリ", "ゲーム", "ニュースアプリ"].sample(2).each { |name| u.user_apps.create!(name: name) }
end
people[1..3].each { |u| demo.active_follows.create!(followed: u) }

# 過去の沈没（今週分）
samples = [[1, 12], [2, 45], [3, 95], [4, 7], [5, 32], [0, 18], [2, 160], [1, 70]]
samples.each_with_index do |(idx, minutes), i|
  user = people[idx]
  finished_at = Time.current - (i * 47).minutes
  Dive.start!(user, user.apps.first, at: finished_at - minutes.minutes)
  Dive.finish!(user, user.apps.first, at: finished_at)
end

# 計測不能（3時間以上）
Dive.start!(people[3], people[3].apps.first, at: 4.hours.ago)
Dive.expire_stale!

people[5].pause!

FeedItem.dive.limit(6).each do |item|
  people.sample(3).each do |u|
    item.reactions.find_or_create_by!(user: u, kind: NumaRules::STAMPS.keys.sample)
  end
end

puts "完了！ demo@example.com / password でログインできます"
