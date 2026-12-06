require "rails_helper"

RSpec.describe "ひとこと（言い訳）", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }
  let(:dive) do
    user.dives.create!(app_key: "k", app_name: "動画アプリ", started_at: 40.minutes.ago,
                       ended_at: Time.current, status: :surfaced, duration_seconds: 2400)
  end

  before { sign_in user }

  it "自分の沈没にひとことを添えて、変えて、取り消せる" do
    patch dive_excuse_path(dive, kind: "slept")
    expect(dive.reload.excuse_label).to eq "寝落ちしちゃった"

    patch dive_excuse_path(dive, kind: "bgm")
    expect(dive.reload.excuse).to eq "bgm"

    delete dive_excuse_path(dive)
    expect(dive.reload.excuse).to be_nil
  end

  it "候補にないひとことは付けられない" do
    patch dive_excuse_path(dive, kind: "hack")
    expect(response).to have_http_status(:unprocessable_content)
    expect(dive.reload.excuse).to be_nil
  end

  it "他人の沈没にはひとことを付けられない" do
    sign_in create(:user)
    patch dive_excuse_path(dive, kind: "slept")
    expect(response).to have_http_status(:not_found)
    expect(dive.reload.excuse).to be_nil
  end
end
