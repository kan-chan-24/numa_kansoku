class CreateDives < ActiveRecord::Migration[8.0]
  def change
    create_table :dives do |t|
      t.references :user, null: false, foreign_key: true
      t.string :app_key, null: false
      t.datetime :started_at, null: false
      t.datetime :ended_at
      t.integer :duration_seconds
      t.integer :status, null: false, default: 0
      t.string :conversion_text

      t.timestamps
    end
    add_index :dives, [:user_id, :status]
    add_index :dives, [:status, :started_at]
  end
end
