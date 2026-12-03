namespace :vapid do
  desc "Web Push用のVAPIDキーを作る（RenderのEnvironmentに貼る）"
  task :generate do
    require "web-push"
    key = WebPush.generate_key
    puts "VAPID_PUBLIC_KEY=#{key.public_key}"
    puts "VAPID_PRIVATE_KEY=#{key.private_key}"
  end
end
