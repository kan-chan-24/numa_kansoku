class TokensController < ApplicationController
  def update
    current_user.regenerate_token
    redirect_to mypage_path, notice: "専用URLを再発行しました。ショートカットのURLも貼り替えてください"
  end
end
