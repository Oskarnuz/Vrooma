class ProductsController < ApplicationController
  def index
    products = Product.active.with_attached_images

    products = products.where(category_id: params[:category_id]) if params[:category_id].present?
    products = products.where('name ILIKE ?', "%#{params[:q]}%")  if params[:q].present?
    products = products.in_stock if params[:in_stock].present?

    products = products.ordered

    @pagy, @products   = pagy(products, limit: 12)
    @categories        = Category.active.ordered
    @selected_category = Category.find_by(id: params[:category_id])
  end

  def show
    @product      = Product.active.with_attached_images.find_by!(slug: params[:id])
    @related      = Product.active.in_stock
                           .where(category_id: @product.category_id)
                           .where.not(id: @product.id)
                           .limit(4).with_attached_images
  end
end
