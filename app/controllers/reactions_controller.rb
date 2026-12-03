class ReactionsController < ApplicationController
  def create
    feed_item = FeedItem.find(params[:feed_item_id])
    kind = params[:kind].to_s
    return head :unprocessable_entity unless NumaRules::STAMPS.key?(kind)

    existing = feed_item.reactions.find_by(user: current_user, kind: kind)
    existing ? existing.destroy : feed_item.reactions.create!(user: current_user, kind: kind)
    redirect_back fallback_location: timeline_path
  end
end
