require 'csv';
require 'date';

class OrdersController < ApplicationController
  before_action :set_order, only: %i[ show edit update destroy ]
 
  # GET /orders or /orders.json
  def index
    @orders = Order.order(:order_no)
    respond_to  do |format|
      format.html
      format.csv do
        send_data Order.to_csv(@orders), filename: ["Orders", Date.today.to_s,".csv"].join("_"), content_type: 'text/csv'
      end
      format.pdf do
        render pdf: ["Orders", Date.today.to_s].join("_"), template: "orders/orderspdf", formats: [:html]
      end
    end
  end

  # GET /orders/1 or /orders/1.json
  def show
    respond_to do |format|
      format.html
      format.pdf do
        render pdf: ["Orders", Date.today.to_s].join("_"), template: "orders/order", formats: [:html]
      end
    end
  end

  def import
    file = params[:file]
    return redirect_to orders_path, notice: "only CSV files are allowed." unless file.content_type == "text/csv"
    file = File.open(file)
    csv = CSV.parse(file, headers: true)

    csv.each do |raw|
      order = Order.create(
        order_no: raw["Order Number"],
        created_date: Date.parse(raw["Created Date"]),
        customer_name: raw["Customer Name"],
        order_status: raw["Order Status"]
      )

      next unless order.persisted? #skip if order creation is failed

      product = Product.find_by(product_code: raw["Product Number"])
      next unless product # skip if product not found

      order_item = OrderItem.create(
        order: order,
        product: product,
        expected_delivery_date:  Date.parse(raw["Created Date"])+10,
        quantity: raw["Quantity"],
        status: raw["Product Status"],
        unit_price: product.price
      )
      unless order_item.status == "cancelled"
        inventory = Inventory.find_by(product: product)
        if inventory.present?
          inventory.quantity_in_stock -= order_item.quantity
          inventory.save
        end
      end

      # order_hash = {}
      # order_item_hash ={}
      # order_hash[:order_no] = raw["Order Number"]
      # order_hash[:created_date] = Date.parse(raw["Created Date"])
      # order_hash[:customer_name] = raw["Customer Name"]
      # order_hash[:order_status]= raw["Order Status"]
      # @order = Order.create(order_hash)


      # order_item_hash[:excepted_delivery_date] = Date.parse(raw["Created Date"])+10
      # order_item_hash[:quantity] = raw["Quantity"]
      # order_item_hash[:status] = raw["Product Status"]
      # @product = Product.find_by(product_code: raw["Product Number"])
      # order_item_hash[:price] = product.price
      # order_items = OrderItem.create(order_item_hash)

      
    end
   
    return redirect_to orders_path, notice: "Orders imported!"
    
  end
  # GET /orders/new
  def new
    @order = Order.new
  end

  # GET /orders/1/edit
  def edit
  end

  # POST /orders or /orders.json
  def create
    @order = Order.new(order_params)

    respond_to do |format|
      if @order.save
        format.html { redirect_to @order, notice: "Order was successfully created." }
        format.json { render :show, status: :created, location: @order }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @order.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /orders/1 or /orders/1.json
  def update
    
    respond_to do |format|
      if @order.update(order_params)
        product = Product.find_by(product_code: order_params[:product_code])
        if product.present?
          if order_params[:order_status] == "cancelled" && product.order
            product.order= nil
          else
            product.order= @order
          end
          product.save
        end
        format.html { redirect_to @order, notice: "Order was successfully updated." }
        format.json { render :show, status: :ok, location: @order }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @order.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /orders/1 or /orders/1.json
  def destroy
    authorize @order
    @order.destroy!

    respond_to do |format|
      format.html { redirect_to orders_path, status: :see_other, notice: "Order was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_order
      @order = Order.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def order_params
      params.expect(order: [ :order_no, :created_date, :excepted_delivery_date, :customer_name, :order_status, :product_code ])
    end
end
