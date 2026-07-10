class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  validates :quantity,   numericality: { greater_than: 0 }
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }

  def subtotal
    quantity * unit_price
  end

  def formatted_subtotal
    ActiveSupport::NumberHelper.number_to_currency(
      subtotal, unit: '$', precision: 0, delimiter: '.', format: '%u%n'
    )
  end
end
