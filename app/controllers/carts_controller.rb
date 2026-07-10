class CartsController < ApplicationController
  def show
    @cart_items = current_cart_items
    @subtotal   = @cart_items.sum { |i| i.subtotal }
  end
end
