# 換算文を丁寧語にそろえる（例：「カップ麺が3個できた」→「カップ麺が3個できました」）
class PolitenConversionTexts < ActiveRecord::Migration[8.0]
  def up
    execute <<~SQL
      UPDATE dives
      SET conversion_text = regexp_replace(conversion_text, 'た$', 'ました')
      WHERE conversion_text LIKE '%た' AND conversion_text NOT LIKE '%ました'
    SQL
  end

  def down
    execute <<~SQL
      UPDATE dives
      SET conversion_text = regexp_replace(conversion_text, 'ました$', 'た')
      WHERE conversion_text LIKE '%ました'
    SQL
  end
end
