module Admin
  class OrdersController < BaseController
    before_action :set_order, only: [:show, :update]

    def index
      orders = Order.includes(:user, :order_items).recent

      orders = orders.where(status: params[:status])              if params[:status].present?
      orders = orders.where('number ILIKE ? OR guest_email ILIKE ?',
               "%#{params[:q]}%", "%#{params[:q]}%")             if params[:q].present?

      @pagy, @orders = pagy(orders, limit: 20)
    end

    def show
      @order_items = @order.order_items.includes(:product)
    end

    def update
      new_status = params[:order][:status]

      if Order.statuses.key?(new_status)
        attrs = { status: new_status }
        attrs[:shipped_at]   = Time.current if new_status == 'shipped'
        attrs[:delivered_at] = Time.current if new_status == 'delivered'
        attrs[:tracking_number] = params[:order][:tracking_number] if params[:order][:tracking_number].present?
        attrs[:tracking_url]    = params[:order][:tracking_url]    if params[:order][:tracking_url].present?

        @order.update!(attrs)
        OrderMailer.status_update(@order).deliver_later if new_status.in?(%w[shipped delivered])
        redirect_to admin_order_path(@order), notice: "Estado actualizado a '#{@order.status_label}'."
      else
        redirect_to admin_order_path(@order), alert: 'Estado inválido.'
      end
    end

    private

    def set_order
      @order = Order.find(params[:id])
    end
  end
end
