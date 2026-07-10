module Admin
  class DashboardController < BaseController
    def index
      @orders_today     = Order.where(created_at: Time.current.beginning_of_day..).count
      @revenue_today    = Order.paid.where(paid_at: Time.current.beginning_of_day..).sum(:total)
      @pending_orders   = Order.pending.count + Order.paid.count
      @low_stock        = Product.active.where('stock <= 5').count
      @recent_orders    = Order.recent.limit(8).includes(:order_items)
    end
  end
end
