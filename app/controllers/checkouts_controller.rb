class CheckoutsController < ApplicationController
  before_action :ensure_cart_not_empty, only: [:new, :create]

  def new
    # Step 1: Shipping/contact info form
    @cart_items = current_cart_items
    @subtotal   = @cart_items.sum(&:subtotal)
  end

  def create
    # Step 2: Create order + redirect to Stripe Checkout
    @cart_items = current_cart_items
    subtotal    = @cart_items.sum(&:subtotal)

    order = build_order(subtotal)

    unless order.save
      flash.now[:alert] = order.errors.full_messages.to_sentence
      @subtotal = subtotal
      render :new, status: :unprocessable_entity and return
    end

    session_url = create_stripe_session(order, @cart_items)

    if session_url
      redirect_to session_url, allow_other_host: true
    else
      order.destroy
      redirect_to new_checkout_path, alert: 'Error al conectar con el sistema de pagos. Intenta nuevamente.'
    end
  rescue Stripe::StripeError => e
    Rails.logger.error "Stripe error: #{e.message}"
    order&.destroy
    redirect_to new_checkout_path, alert: 'Error en el procesamiento de pago.'
  end

  def success
    session_id = params[:session_id]
    @order = Order.find_by(stripe_checkout_session_id: session_id)

    if @order
      clear_cart
    else
      redirect_to root_path
    end
  end

  def cancel
    redirect_to cart_path, notice: 'Pago cancelado. Tu carrito sigue guardado.'
  end

  private

  def build_order(subtotal)
    Order.new(
      user:                current_user,
      guest_email:         current_user ? nil : params[:email],
      guest_name:          current_user ? nil : "#{params[:first_name]} #{params[:last_name]}".strip,
      guest_phone:         current_user ? nil : params[:phone],
      shipping_first_name: params[:first_name],
      shipping_last_name:  params[:last_name],
      shipping_phone:      params[:phone],
      shipping_address:    params[:address],
      shipping_city:       params[:city],
      shipping_state:      params[:state],
      shipping_country:    params[:country].presence || 'Colombia',
      shipping_zip:        params[:zip],
      subtotal:            subtotal,
      shipping_cost:       0,
      total:               subtotal,
      notes:               params[:notes],
      status:              :pending
    )
  end

  def create_stripe_session(order, cart_items)
    contact_email = order.contact_email

    line_items = cart_items.map do |item|
      {
        price_data: {
          currency:     'cop',
          unit_amount:  item.product.price,
          product_data: {
            name:  item.product.name,
            description: item.variant_name
          }
        },
        quantity: item.quantity
      }
    end

    stripe_session = Stripe::Checkout::Session.create(
      payment_method_types: ['card'],
      line_items:           line_items,
      mode:                 'payment',
      customer_email:       contact_email,
      success_url:          checkout_success_url(session_id: '{CHECKOUT_SESSION_ID}'),
      cancel_url:           checkout_cancel_url,
      metadata: {
        order_id:    order.id,
        order_token: order.secure_token
      },
      payment_intent_data: {
        metadata: { order_id: order.id }
      }
    )

    order.update!(stripe_checkout_session_id: stripe_session.id)

    # Save order items now
    cart_items.each do |item|
      order.order_items.create!(
        product:      item.product,
        quantity:     item.quantity,
        unit_price:   item.product.price,
        variant_name: item.variant_name
      )
    end

    stripe_session.url
  end

  def clear_cart
    CartItem.for_session(cart_session_id).destroy_all
    session.delete(:cart_id)
  end

  def ensure_cart_not_empty
    if current_cart_items.empty?
      redirect_to cart_path, alert: 'Tu carrito está vacío.'
    end
  end
end
