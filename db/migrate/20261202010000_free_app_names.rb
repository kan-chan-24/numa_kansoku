# 観測するアプリを選択式から自由入力に変更
class FreeAppNames < ActiveRecord::Migration[8.0]
  def up
    add_column :user_apps, :name, :string
    add_column :dives, :app_name, :string

    execute <<~SQL
      UPDATE user_apps SET name = app_key;
      UPDATE dives SET app_name = app_key;
    SQL

    # app_key はURL用のランダムな記号として使う
    select_rows("SELECT id FROM user_apps").each do |(id)|
      execute "UPDATE user_apps SET app_key = '#{SecureRandom.alphanumeric(10)}' WHERE id = #{id}"
    end

    change_column_null :user_apps, :name, false
    change_column_null :dives, :app_name, false
    remove_index :user_apps, [:user_id, :app_key]
    add_index :user_apps, :app_key, unique: true
    add_index :user_apps, [:user_id, :name], unique: true
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
