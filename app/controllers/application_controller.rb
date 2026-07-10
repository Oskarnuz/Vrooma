class ApplicationController < ActionController::Base
  include Pagy::Backend

  before_action :set_cart_count
  before_action :configure_permitted_parameters, if: :devise_controller?

  protect_from_forgery with: :exception

  helper_method :current_cart_items, :cart_count, :format_cop

  private

  def format_cop(amount)
    ActiveSupport::NumberHelper.number_to_currency(
      amount.to_i,
      unit: '$',
      precision: 0,
      delimiter: '.',
      separator: ',',
      format: '%u%n'
    )
  end

  def cart_session_id
    session[:cart_id] ||= SecureRandom.uuid
  end

  def current_cart_items
    @current_cart_items ||= CartItem.for_session(cart_session_id).includes(:product)
  end

  def cart_count
    @cart_count ||= current_cart_items.sum(:quantity)
  end

  def set_cart_count
    @cart_count = cart_count
  end

  def require_admin!
    redirect_to root_path, alert: 'Acceso no autorizado.' unless current_user&.admin?
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up,        keys: [:first_name, :last_name, :phone])
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name, :last_name, :phone])
  end
end
