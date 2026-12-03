require "rails_helper"

RSpec.describe Dive do
  let(:user) { create(:user) }
  let(:insta) { user.user_apps.create!(name: "インスタ") }
  let(:video) { user.user_apps.create!(name: "動画アプリ") }
  let(:now) { Time.current }

  it "5分以上なら沈没報告が公開される" do
    Dive.start!(user, insta, at: now - 32.minutes)
    expect(Dive.finish!(user, insta, at: now)).to eq :surfaced
    dive = user.dives.last
    expect(dive.title).to eq "肩まで"
    expect(dive.app_name).to eq "インスタ"
    expect(dive.conversion_text).to be_present
    expect(user.feed_items.dive.count).to eq 1
    expect(dive.notification_body).to start_with("インスタ 32分 この時間で、")
  end

  it "5分未満は記録しない" do
    Dive.start!(user, insta, at: now - 4.minutes)
    expect(Dive.finish!(user, insta, at: now)).to eq :too_short
    expect(user.dives.count).to eq 0
  end

  it "3時間たっても閉じなければ計測不能になる" do
    Dive.start!(user, video, at: now - 3.hours - 1.minute)
    Dive.expire_stale!(now: now)
    dive = user.dives.last
    expect(dive).to be_unmeasurable
    expect(dive.title).to eq "計測不能"
    expect(dive.duration_label).to eq "3時間以上"
  end

  it "称号の境目" do
    { 5 => "水たまり", 15 => "ひざ下", 30 => "肩まで", 60 => "素潜り", 90 => "深海", 150 => "マリアナ海溝" }.each do |min, title|
      expect(NumaRules.title_for(min * 60).first).to eq title
    end
  end

  it "アプリのはしごは別々の記録になる" do
    Dive.start!(user, insta, at: now - 20.minutes)
    Dive.start!(user, video, at: now - 10.minutes)
    Dive.finish!(user, insta, at: now - 10.minutes)
    Dive.finish!(user, video, at: now)
    expect(user.dives.published.pluck(:app_name)).to contain_exactly("インスタ", "動画アプリ")
  end

  it "あとで名前を変えても、沈没中の記録は開いたときの名前のまま" do
    Dive.start!(user, insta, at: now - 10.minutes)
    insta.update!(name: "いんすた")
    Dive.finish!(user, insta, at: now)
    expect(user.dives.last.app_name).to eq "インスタ"
  end

  it "一時停止中は記録しない" do
    user.pause!
    expect(Dive.start!(user, insta)).to eq :paused
    expect(user.feed_items.paused.count).to eq 1
  end
end
