class ProductsController < ApplicationController
  before_action :set_product, only: %i[ show edit update destroy ]

  # GET /products or /products.json
  def index
    @q = Product.ransack(params[:q])
    @products = @q.result(distinct: true).order(:product_code)
    respond_to do |format|
      format.html
      format.csv
    end
  end

  # GET /products/1 or /products/1.json
  def show
  end

  # GET /products/new
  def new
    @product = Product.new
    @product.build_inventory
  end

  # GET /products/1/edit
  def edit
  end

  # POST /products or /products.json
  def create
    @product = Product.new(product_params)
    
    prefix = @product.category.to_s[0..1].upcase.presence || "PR"
    last_code = Product.where("product_code LIKE ?", "#{prefix}%")
                        .order(:product_code)
                        .last
                      &.product_code
  
    number = last_code.present? ? last_code[-3..].to_i + 1 : 1 
    new_product_code = "#{prefix}#{number.to_s.rjust(3, '0')}"

    @product.product_code = new_product_code
   
    if @product.inventory
      @product.inventory.product = @product
    end
   
    respond_to do |format|
      if @product.save
        current_user.add_role(:creator, @product)
        format.html { redirect_to @product, notice: "Product was successfully created." }
        format.json { render :show, status: :created, location: @product }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @product.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /products/1 or /products/1.json
  def update
    respond_to do |format|
      if @product.update(product_params)
        format.html { redirect_to @product, notice: "Product was successfully updated." }
        format.json { render :show, status: :ok, location: @product }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @product.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /products/1 or /products/1.json
  def destroy
    @product.destroy!

    respond_to do |format|
      format.html { redirect_to products_path, status: :see_other, notice: "Product was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_product
      @product = Product.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def product_params
      params.require(:product).permit(
        :category,
        :material,
        :description,
        :price,
        :image,
        inventory_attributes: [:quantity_in_stock, :restock_level, :last_restocked_at]
      )
    end

  #   def generate_product_code(category)
  #     prefix = category_code_prefix(category)
  #     last_code = Product.where("product_code LIKE ?", "#{prefix}%")
  #                        .order(:product_code)
  #                        .last
  # &.product_code
   
  #     number = last_code.present? ? last_code[-3..].to_i + 1 : 1
  #     "#{prefix}#{number.to_s.rjust(3, '0')}"
  #   end
   
    # def category_code_prefix(category)
    #   category.to_s[0..1].upcase.presence || "PR"
    # end
end
