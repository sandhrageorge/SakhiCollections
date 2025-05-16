class Product < ApplicationRecord
  has_rich_text :description
  has_one_attached :image
  has_one :inventory, dependent: :destroy
  has_many :order_items
  has_many :orders, through: :order_items

  accepts_nested_attributes_for :inventory

  resourcify
  has_many :users, through: :roles, class_name: 'User', source: :users

  # has_many :creators, ->{ where(:role => { name: :creator})}, through: :roles, class_name: 'User', source: :users

  def self.ransackable_attributes(auth_object = nil)
    %w[category material product_code]
  end

  def self.ransackable_associations(auth_object = nil)
    ["images_attachments", "images_blobs", "order", "rich_text_description"]
  end

  def needs_restock?
    inventory.quantity_in_stock < inventory.restock_level
  end

  def reduce_stock!(quantity)
    if quantity_in_stock >= quantity
      update!(quantity_in_stock: quantity_in_stock - quantity)
    else
      raise StandardError, "Insufficient stock"
    end
  end
end
