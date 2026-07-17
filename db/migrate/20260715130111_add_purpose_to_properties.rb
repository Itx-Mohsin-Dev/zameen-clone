class AddPurposeToProperties < ActiveRecord::Migration[8.1]
  def change
    add_column :properties, :purpose, :integer
  end
end
