module Webhooks
  class StripeController < ApplicationController
    skip_before_action :verify_authenticity_token
    skip_before_action :set_cart_count

    def create
      payload    = request.body.read
      sig_header = request.env['HTTP_STRIPE_SIGNATURE']
      endpoint_secret = ENV['STRIPE_WEBHOOK_SECRET']

      begin
        event = Stripe::Webhook.construct_event(payload, sig_header, endpoint_secret)
      rescue JSON::ParserError, Stripe::SignatureVerificationError => e
        Rails.logger.error "Stripe webhook error: #{e.message}"
        head :bad_request and return
      end

      case event['type']
      when 'checkout.session.completed'
        handle_checkout_completed(event['data']['object'])
      when 'payment_intent.succeeded'
        handle_payment_intent_succeeded(event['data']['object'])
      end

      head :ok
    end

    private

    def handle_checkout_completed(session)
      order = Order.find_by(stripe_checkout_session_id: session['id'])
      return unless order&.pending?

      order.update!(
        status: :paid,
        stripe_payment_intent_id: session['payment_intent'],
        paid_at: Time.current
      )

      OrderMailer.confirmation(order).deliver_later
      OrderMailer.admin_notification(order).deliver_later
    end

    def handle_payment_intent_succeeded(payment_intent)
      order = Order.find_by(stripe_payment_intent_id: payment_intent['id'])
      return unless order&.pending?

      order.update!(status: :paid, paid_at: Time.current)
    end
  end
end
