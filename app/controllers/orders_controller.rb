class OrdersController < ApplicationController
  def show
    @order = Order.find_by!(secure_token: params[:token])

    # If logged in, verify the order belongs to them (or is a guest order)
    if current_user && @order.user && @order.user != current_user
      redirect_to root_path, alert: 'No tienes acceso a este pedido.'
    end
  end
end
