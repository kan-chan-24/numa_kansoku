# 自分のスマホにWeb Push通知を送る（VAPIDキーが未設定なら何もしない）
class PushNotifyJob < ApplicationJob
  queue_as :default

  def perform(user_id, title, body, path)
    return if ENV["VAPID_PUBLIC_KEY"].blank? || ENV["VAPID_PRIVATE_KEY"].blank?

    user = User.find_by(id: user_id)
    return unless user

    message = { title: title, body: body, path: path }.to_json
    user.push_subscriptions.find_each do |sub|
      WebPush.payload_send(
        message: message,
        endpoint: sub.endpoint,
        p256dh: sub.p256dh,
        auth: sub.auth,
        vapid: {
          subject: ENV.fetch("VAPID_SUBJECT", "mailto:admin@example.com"),
          public_key: ENV["VAPID_PUBLIC_KEY"],
          private_key: ENV["VAPID_PRIVATE_KEY"]
        }
      )
    rescue WebPush::ExpiredSubscription, WebPush::InvalidSubscription
      sub.destroy
    rescue StandardError => e
      Rails.logger.warn("[push] #{e.class}: #{e.message}")
    end
  end
end
