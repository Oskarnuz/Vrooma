class StorefrontController < ApplicationController
  def home
    @featured_products = Product.active.featured.in_stock.ordered.limit(8).with_attached_images
    @categories        = Category.active.ordered.includes(:products)
    @new_arrivals      = Product.active.in_stock.order(created_at: :desc).limit(4).with_attached_images
  end
end
