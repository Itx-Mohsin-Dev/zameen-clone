class CreateProperties < ActiveRecord::Migration[8.1]
  def change
    create_table :properties do |t|
      t.string :title
      t.text :description
      t.string :location
      t.string :city
      t.decimal :price
      t.integer :property_type
      t.integer :bedrooms
      t.integer :bathrooms
      t.decimal :area
      t.integer :status
      t.integer :views_count
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
