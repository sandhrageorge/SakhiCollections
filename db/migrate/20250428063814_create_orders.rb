class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.string :order_no
      t.string :category
      t.string :customer_name
      t.string :order_status
      t.date :created_date

      t.timestamps
    end
  end
end
