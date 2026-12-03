class CreateReactions < ActiveRecord::Migration[8.0]
  def change
    create_table :reactions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :feed_item, null: false, foreign_key: true
      t.string :kind, null: false

      t.timestamps
    end
    add_index :reactions, [:feed_item_id, :user_id, :kind], unique: true
  end
end
