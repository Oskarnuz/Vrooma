module Account
  class OrdersController < BaseController
    def index
      @pagy, @orders = pagy(current_user.orders.recent, limit: 10)
    end

    def show
      @order = current_user.orders.find_by!(secure_token: params[:id])
      @order_items = @order.order_items.includes(:product)
    end
  end
end
