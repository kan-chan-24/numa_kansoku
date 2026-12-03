require "rails_helper"

RSpec.describe "ショートカット用API", type: :request do
  let(:user) { create(:user) }
  let(:user_app) { user.user_apps.create!(name: "インスタ") }

  it "トークンとアプリの記号で本人とアプリを判定して記録する" do
    travel_to(40.minutes.ago) { get api_dive_start_path(token: user.token, app: user_app.app_key) }
    get api_dive_finish_path(token: user.token, app: user_app.app_key)
    expect(response.body).to include "公開"
    expect(user.dives.published.last.app_name).to eq "インスタ"
  end

  it "トークンが無効なら404" do
    get api_dive_start_path(token: "nope", app: user_app.app_key)
    expect(response).to have_http_status(:not_found)
  end

  it "他人のアプリの記号では記録できない" do
    other_app = create(:user).user_apps.create!(name: "動画アプリ")
    get api_dive_start_path(token: user.token, app: other_app.app_key)
    expect(response).to have_http_status(:not_found)
  end

  it "登録できるアプリは3つまで" do
    3.times { |i| user.user_apps.create!(name: "アプリ#{i}") }
    expect(user.user_apps.build(name: "4つめ")).not_to be_valid
  end

  it "退会したら記録もすべて消える" do
    travel_to(40.minutes.ago) { get api_dive_start_path(token: user.token, app: user_app.app_key) }
    get api_dive_finish_path(token: user.token, app: user_app.app_key)
    expect { user.destroy }.to change(FeedItem, :count).by(-1)
  end
end
