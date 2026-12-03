# みんなの沈没観測所 〜つい見ちゃった時間、ぜんぶバレる〜

ショート動画やSNSのアプリを「開いて閉じるだけ」で沈没時間を自動記録し、みんなに公開するアプリです（iPhone専用）。

## 技術構成
- Ruby 3.3.6 / Rails 8.0 / PostgreSQL
- Hotwire（Turbo・Stimulus）/ Tailwind CSS v4 + DaisyUI 5（Node.jsなし）
- Devise（ログイン）/ web-push（通知）/ RSpec
- 本番：Render（Web Service）＋ Neon（PostgreSQL）

---

## 1. PCのlocalhostで動かす（Docker）

```bash
docker compose build
docker compose up
```

別のターミナルで、サンプルデータを入れます（画面確認用）。

```bash
docker compose exec web bin/rails db:seed
```

ブラウザで http://localhost:3000 を開き、`demo@example.com` / `password` でログインできます。

### ショートカットなしで動作を試す
マイページの「🧪 テスト送信」から確認できます。
- 「開いた」「閉じた」：ショートカットと同じ処理を手動で送る
- 「7分」「32分」「95分」「180分」：その時間沈んだことにして、すぐ沈没報告を作る（開発環境のみ）

### テスト
```bash
docker compose exec web bundle exec rspec
```

---

## 2. Renderにデプロイする

### Neon
1. Neonでデータベースを作り、接続URL（`postgresql://...`）をコピー

### Render（New → Web Service）
| 項目 | 値 |
|---|---|
| Language | Ruby |
| Build Command | `bin/render-build.sh` |
| Start Command | `bundle exec puma -C config/puma.rb` |

**Environment（環境変数）**
| キー | 値 |
|---|---|
| `DATABASE_URL` | NeonのURL |
| `SECRET_KEY_BASE` | `bin/rails secret` の出力 |
| `APP_HOST` | RenderのURLのホスト部分（例：`numa-kansoku.onrender.com`） |
| `VAPID_PUBLIC_KEY` / `VAPID_PRIVATE_KEY` | `bin/rails vapid:generate` の出力 |
| `VAPID_SUBJECT` | `mailto:あなたのメールアドレス` |
| `CRON_SECRET` | 長いランダム文字列（`bin/rails secret` でOK） |
| `ENABLE_TEST_TOOLS` | 本番でも「○分沈んだことにする」ボタンを出すなら `true`（任意） |

### 3時間の「計測不能」を時間どおりに判定する（cron-job.org）
タイムラインやランキングを開いたときにも判定されますが、観測限界の通知をすぐ届けるには、cron-job.orgで次のURLを **10分ごと** に呼んでください。

```
https://あなたのアプリ.onrender.com/cron/expire?secret=CRON_SECRETの値
```

> Renderの無料プランは、しばらくアクセスがないと眠ります。cronで定期的に呼ぶと、ショートカットからのアクセスも速くなります。

---

## 3. デプロイ後に確認すること（実機）
1. iPhoneのSafariで本番URLを開いて観測員登録
2. 初回設定（チュートリアル）でショートカットを設定 → 動作テストで「受信しました」になるか
3. ホーム画面に追加 → マイページで「通知をONにする」
4. マイページの「32分」ボタン（`ENABLE_TEST_TOOLS=true` のとき）で、通知が届くか

---

## 主な仕様
- 5分未満は記録しない／3時間たっても閉じなければ「計測不能」（理由は問わず公開）
- 称号：水たまり（5分）→ ひざ下（15分）→ 肩まで（30分）→ 素潜り（1時間）→ 深海（1時間30分）→ マリアナ海溝（2時間30分）→ 計測不能
- 換算文はランダム（`app/models/numa_rules.rb` の `CONVERSIONS` に追加できます）
- 全域観測／局地観測（フォローした観測員）、スタンプ、週間ランキング（全体・局地観測）
- 一時停止・再開は公開される／退会は報告なし・記録はすべて削除
- 通知は自分にだけ（「沈没が公開されました」「【観測限界】」）

## ショートカットから呼ぶURL
```
開いたとき：/api/dives/start?token=あなたのトークン&app=アプリの記号
閉じたとき：/api/dives/finish?token=あなたのトークン&app=アプリの記号
```
`app` は観測アプリごとのランダムな記号です。観測するアプリはユーザーが自由に名前をつけて最大3つ登録でき、マイページにコピー用のURLが表示されます。名前を変えてもURLはそのまま使えます。

## 主なファイル
| 場所 | 内容 |
|---|---|
| `app/models/numa_rules.rb` | 称号・換算・スタンプ・アイコンの定義 |
| `app/models/user_app.rb` | ユーザーが登録した観測アプリ（自由な名前） |
| `app/models/dive.rb` | 沈没の記録（開始・浮上・計測不能） |
| `app/models/weekly_ranking.rb` | 週間ランキングの集計 |
| `app/controllers/api/dives_controller.rb` | ショートカットからの受け口 |
| `app/jobs/push_notify_job.rb` | Web Push通知 |
| `app/views/tutorials/` | 初回設定（観測員登録） |

## 本リリースでやりたいこと
- 隠す機能（隠しても深さだけは公開）
- アイコン画像のアップロード
- 配布用ショートカット
