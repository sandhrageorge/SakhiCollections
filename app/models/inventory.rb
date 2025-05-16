class Inventory < ApplicationRecord
  belongs_to :product
  validates :quantity_in_stock, numericality: { greater_than_or_equal_to: 0 }
  validates :restock_level, numericality: { greater_than_or_equal_to: 0 }

  validates :product, presence: true
end
