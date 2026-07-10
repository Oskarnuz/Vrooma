class CartItem < ApplicationRecord
  belongs_to :product

  validates :session_id, presence: true
  validates :quantity,   numericality: { greater_than: 0 }

  scope :for_session, ->(sid) { where(session_id: sid) }

  def subtotal
    quantity * product.price
  end
end
