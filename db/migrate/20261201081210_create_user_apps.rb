class CreateUserApps < ActiveRecord::Migration[8.0]
  def change
    create_table :user_apps do |t|
      t.references :user, null: false, foreign_key: true
      t.string :app_key, null: false

      t.timestamps
    end
    add_index :user_apps, [:user_id, :app_key], unique: true
  end
end
