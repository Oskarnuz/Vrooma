class Order < ApplicationRecord
  belongs_to :user, optional: true
  has_many   :order_items, dependent: :destroy
  has_many   :products, through: :order_items

  enum :status, {
    pending:    0,
    paid:       1,
    processing: 2,
    shipped:    3,
    delivered:  4,
    cancelled:  5
  }

  validates :number,       presence: true, uniqueness: true
  validates :secure_token, presence: true, uniqueness: true
  validates :total,        numericality: { greater_than_or_equal_to: 0 }

  before_validation :set_number, :set_secure_token, on: :create

  scope :recent, -> { order(created_at: :desc) }

  def contact_email
    user&.email || guest_email
  end

  def contact_name
    user&.full_name || guest_name
  end

  def formatted_total
    ActiveSupport::NumberHelper.number_to_currency(
      total, unit: '$', precision: 0, delimiter: '.', format: '%u%n'
    )
  end

  def status_badge_class
    {
      'pending'    => 'badge-pending',
      'paid'       => 'badge-paid',
      'processing' => 'badge-processing',
      'shipped'    => 'badge-shipped',
      'delivered'  => 'badge-delivered',
      'cancelled'  => 'badge-cancelled'
    }[status] || 'bg-secondary'
  end

  def status_label
    {
      'pending'    => 'Pendiente',
      'paid'       => 'Pagado',
      'processing' => 'En preparación',
      'shipped'    => 'Enviado',
      'delivered'  => 'Entregado',
      'cancelled'  => 'Cancelado'
    }[status]
  end

  private

  def set_number
    return if number.present?
    date_str = Time.current.strftime('%Y%m%d')
    last_num = Order.where("number LIKE ?", "VRM-#{date_str}-%")
                    .count + 1
    self.number = "VRM-#{date_str}-#{last_num.to_s.rjust(4, '0')}"
  end

  def set_secure_token
    self.secure_token = SecureRandom.urlsafe_base64(16) if secure_token.blank?
  end
end
