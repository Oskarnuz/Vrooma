module Admin
  class ProductsController < BaseController
    before_action :set_product, only: [:show, :edit, :update, :destroy, :toggle_active]

    def index
      products = Product.with_attached_images.includes(:category)
      products = products.where('name ILIKE ?', "%#{params[:q]}%") if params[:q].present?
      products = products.where(category_id: params[:category_id])  if params[:category_id].present?
      products = products.where(active: params[:active] == '1')     if params[:active].present?

      @pagy, @products = pagy(products.order(:position, :name), limit: 20)
      @categories      = Category.active.ordered
    end

    def new
      @product    = Product.new
      @categories = Category.active.ordered
    end

    def create
      @product = Product.new(product_params)
      if @product.save
        redirect_to admin_products_path, notice: "Producto '#{@product.name}' creado exitosamente."
      else
        @categories = Category.active.ordered
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @categories = Category.active.ordered
    end

    def update
      if @product.update(product_params)
        redirect_to admin_products_path, notice: "Producto actualizado."
      else
        @categories = Category.active.ordered
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @product.destroy
      redirect_to admin_products_path, notice: 'Producto eliminado.'
    end

    def toggle_active
      @product.update!(active: !@product.active)
      redirect_to admin_products_path,
                  notice: "Producto #{@product.active? ? 'activado' : 'desactivado'}."
    end

    private

    def set_product
      @product = Product.find(params[:id])
    end

    def product_params
      params.require(:product).permit(
        :name, :description, :price, :stock,
        :active, :featured, :category_id, :position,
        images: []
      )
    end
  end
end
