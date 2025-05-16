class CreateInventories < ActiveRecord::Migration[8.0]
  def change
    create_table :inventories do |t|
      t.references :product, null: false, foreign_key: true
      t.integer :quantity_in_stock
      t.integer :restock_level
      t.date :last_restocked_at

      t.timestamps
    end
  end
end
