class Product < ApplicationRecord
  belongs_to :category, optional: true
  has_many   :order_items, dependent: :restrict_with_error
  has_many   :cart_items,  dependent: :destroy
  has_many_attached :images

  validates :name,  presence: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :stock, numericality: { greater_than_or_equal_to: 0 }
  validates :slug,  presence: true, uniqueness: true

  before_validation :generate_slug

  scope :active,    -> { where(active: true) }
  scope :featured,  -> { where(featured: true) }
  scope :in_stock,  -> { where('stock > 0') }
  scope :ordered,   -> { order(:position, :name) }

  def in_stock?
    stock > 0
  end

  def formatted_price
    ActiveSupport::NumberHelper.number_to_currency(
      price,
      unit: '$',
      precision: 0,
      delimiter: '.',
      format: '%u%n'
    )
  end

  def main_image
    images.first
  end

  private

  def generate_slug
    self.slug = name.to_s.parameterize if slug.blank?
  end
end
