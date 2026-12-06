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
    # 本当はやりたい・やった方がいいこと
    [1,   "英単語が%{n}個覚えられました"],
    [2,   "本が%{n}ページ読めました"],
    [3,   "スクワットが%{n}セットできました"],
    [3,   "学習メモが%{n}個書けました"],
    [3,   "ニュース記事が%{n}本読めました"],
    [5,   "カラオケで%{n}曲歌えました"],
    [5,   "資格試験の過去問が%{n}問解けました"],
    [7,   "英語のシャドーイングが%{n}回できました"],
    [10,  "学習動画が%{n}本観られました"],
    [10,  "企画のアイデアが%{n}個出せました"],
    [15,  "%{n}km散歩できました"],
    [15,  "プログラミングのエラーが%{n}個解決できました"],
    [24,  "アニメが%{n}話観られました"],
    [40,  "洗濯機が%{n}回まわせました"],
    [60,  "ジムで%{n}回トレーニングできました"],
    [120, "映画が%{n}本観られました"],
    [150, "東京から新大阪まで新幹線で%{n}回行けました"],
    # ちょっとギャグ
    [1,   "早口言葉「生麦生米生卵」が%{n}セット言えました"],
    [2,   "ナマケモノなら%{n}m進めました"],
    [3,   "冷凍ごはんが%{n}回チンできました"],
    [5,   "鏡の前で決め顔の練習が%{n}回できました"],
    [10,  "寝ぐせが%{n}回直せました"],
    [20,  "湯船で%{n}回のぼせられました"],
    [30,  "二度寝が%{n}回できました"],
    [60,  "ハムスターなら回し車で%{n}km走れました"],
    [90,  "サウナで%{n}回ととのえました"],
    [120, "流しそうめん大会が%{n}回ひらけました"],
    # ちょっとギャグ（動物なら・その他）
    [2,   "パンダなら笹を%{n}本食べられました"],
    [8,   "牛なら草を%{n}kg食べられました"],
    [17,  "カタツムリなら%{n}m進めました"],
    [30,  "コアラなら%{n}回うたた寝できました"],
    [4,   "髪の毛が%{n}マイクロメートル伸びました"],
    # やらなくちゃいけないけど、めんどくさいこと
    [1,   "溜まった食器が%{n}枚洗えました"],
    [2,   "未返信のメッセージに%{n}件返せました"],
    [10,  "取り込んだままの洗濯物が%{n}回分たためました"],
    [10,  "お風呂の排水口が%{n}回掃除できました"],
    [5,   "放置していた郵便物が%{n}通開けられました"],
    [10,  "スマホの写真が%{n}百枚整理できました"]
  ].freeze

  # 自分の沈没カードに添えられる「ひとこと」（選択式・変更可）。添えなければ「ガチ」
  EXCUSES = {
    "screen_off" => "そのまま画面消しちゃった",
    "slept"      => "寝落ちしちゃった",
    "bgm"        => "BGM代わりに流してた",
    "research"   => "調べ物してて。",
    "waiting"    => "待ち時間だったから。",
    "no_regret"  => "後悔はしてない！",
    "regret"     => "後悔してる…",
    "serious"    => "マジです。"
  }.freeze

  STAMPS = {
    "okaeri"   => "おかえり",
    "fukasugi" => "深すぎ",
    "wakaru"   => "わかる",
    "honto"    => "ほんとに？",
    "shoganai" => "しょうがないね"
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
