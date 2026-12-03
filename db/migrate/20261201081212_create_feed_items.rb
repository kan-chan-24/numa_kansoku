class CreateFeedItems < ActiveRecord::Migration[8.0]
  def change
    create_table :feed_items do |t|
      t.references :user, null: false, foreign_key: true
      t.references :dive, null: true, foreign_key: true
      t.integer :kind, null: false, default: 0

      t.timestamps
    end
  end
end
