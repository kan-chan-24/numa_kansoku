# アプリ全体のルール（称号・換算・対象アプリ・スタンプ・アイコン）をまとめた場所
module NumaRules
  MIN_SECONDS = 5 * 60          # これ未満は記録しない
  LIMIT_SECONDS = 3 * 60 * 60   # これを超えたら計測不能
  MAX_APPS = 3

  # [最低分数, 称号, 水深レベル]（深い順）
  TITLES = [
    [150, "マリアナ海溝", 6],
    [90,  "深海",         5],
    [60,  "素潜り",       4],
    [30,  "肩まで",       3],
    [15,  "ひざ下",       2],
    [5,   "水たまり",     1]
  ].freeze
  UNMEASURABLE_TITLE = "計測不能".freeze
  UNMEASURABLE_DEPTH = 7

  # [1回あたりの分数, 文面]。%{n} に回数が入る
  CONVERSIONS = [
    [3,   "カップ麺が%{n}個できました"],
    [3,   "歯みがきが%{n}回できました"],
    [3,   "ラジオ体操第一が%{n}回できました"],
    [2,   "本が%{n}ページ読めました"],
    [1,   "英単語が%{n}個覚えられました"],
    [5,   "カラオケで%{n}曲歌えました"],
    [5,   "年賀状が%{n}枚書けました"],
    [10,  "半熟ゆで卵が%{n}回作れました"],
    [10,  "実家に電話が%{n}回できました"],
    [10,  "部屋の掃除機がけが%{n}回できました"],
    [15,  "%{n}km散歩できました"],
    [15,  "パワーナップが%{n}回とれました"],
    [24,  "アニメが%{n}話観られました"],
    [40,  "洗濯機が%{n}回まわせました"],
    [60,  "ジムで%{n}回トレーニングできました"],
    [120, "映画が%{n}本観られました"],
    [150, "東京から新大阪まで新幹線で%{n}回行けました"]
  ].freeze

  STAMPS = {
    "okaeri"   => "おかえり",
    "fukasugi" => "深すぎ",
    "wakaru"   => "わかる"
  }.freeze

  ICONS = %w[🐸 🐟 🐙 🦆 🐢 🦦 🐡 🦀 🪼 🐳 🦭 🐊].freeze

  module_function

  def title_for(seconds, unmeasurable: false)
    return [UNMEASURABLE_TITLE, UNMEASURABLE_DEPTH] if unmeasurable

    minutes = seconds / 60
    found = TITLES.find { |min, _, _| minutes >= min }
    found ? [found[1], found[2]] : ["水たまり", 1]
  end

  def random_conversion(seconds)
    minutes = seconds / 60
    candidates = CONVERSIONS.select { |unit, _| minutes >= unit }
    unit, text = candidates.sample || CONVERSIONS.first
    format(text, n: minutes / unit)
  end

  def format_minutes(seconds)
    minutes = seconds / 60
    return "#{minutes}分" if minutes < 60

    h, m = minutes.divmod(60)
    m.zero? ? "#{h}時間" : "#{h}時間#{m}分"
  end
end
