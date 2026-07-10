class CartItemsController < ApplicationController
  def create
    product = Product.active.find(params[:product_id])

    item = CartItem.find_or_initialize_by(
      session_id:   cart_session_id,
      product_id:   product.id,
      variant_name: params[:variant_name].presence
    )
    item.quantity = (item.quantity || 0) + params[:quantity].to_i.clamp(1, 10)
    item.save!

    redirect_back fallback_location: cart_path,
                  notice: "#{product.name} agregado al carrito."
  rescue ActiveRecord::RecordNotFound
    redirect_back fallback_location: root_path, alert: 'Producto no encontrado.'
  end

  def update
    item = CartItem.for_session(cart_session_id).find(params[:id])

    if params[:quantity].to_i < 1
      item.destroy
    else
      item.update!(quantity: params[:quantity].to_i.clamp(1, 10))
    end

    redirect_to cart_path
  end

  def destroy
    CartItem.for_session(cart_session_id).find(params[:id]).destroy
    redirect_to cart_path, notice: 'Producto eliminado del carrito.'
  end
end
