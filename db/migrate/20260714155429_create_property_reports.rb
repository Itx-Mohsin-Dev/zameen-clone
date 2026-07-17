class CreatePropertyReports < ActiveRecord::Migration[8.1]
  def change
    create_table :property_reports do |t|
      t.references :property, null: false, foreign_key: true
      t.integer :reporter_id
      t.text :reason
      t.datetime :resolved_at

      t.timestamps
    end
  end
end
