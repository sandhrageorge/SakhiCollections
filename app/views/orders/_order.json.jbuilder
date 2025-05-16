json.extract! order, :id, :order_no, :created_date, :excepted_delivery_date, :customer_name, :product_code, :order_status, :created_at, :updated_at
json.url order_url(order, format: :json)
