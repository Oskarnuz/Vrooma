module Account
  class DashboardController < BaseController
    def index
      @recent_orders = current_user.orders.recent.limit(5)
    end
  end
end
