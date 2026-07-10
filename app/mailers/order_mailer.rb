class OrderMailer < ApplicationMailer
  default from: -> { ENV.fetch('ORDERS_FROM_EMAIL', 'noreply@vrooma.co') }

  def confirmation(order)
    @order = order
    mail(
      to:      order.contact_email,
      subject: "¡Tu pedido #{order.number} fue recibido! 🌿 Vrooma"
    )
  end

  def admin_notification(order)
    @order = order
    mail(
      to:      ENV.fetch('ORDERS_NOTIFICATION_EMAIL', 'admin@vrooma.co'),
      subject: "Nuevo pedido #{order.number} — Vrooma"
    )
  end

  def status_update(order)
    @order = order
    subject = case order.status
              when 'shipped'   then "Tu pedido #{order.number} está en camino 🚚"
              when 'delivered' then "Tu pedido #{order.number} fue entregado ✅"
              else "Actualización de tu pedido #{order.number}"
              end
    mail(to: order.contact_email, subject: subject)
  end
end
