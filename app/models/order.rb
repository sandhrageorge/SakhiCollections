class Order < ApplicationRecord
  include GenerateCsv
  has_many :order_items
  has_many :products, through: :order_items

  validates :order_no, :created_date, :customer_name, presence: true
end
