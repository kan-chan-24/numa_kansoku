# 自分の沈没カードに付けられる「言い訳ひとこと」（選択式・変更可）
class AddExcuseToDives < ActiveRecord::Migration[8.0]
  def change
    add_column :dives, :excuse, :string
  end
end
