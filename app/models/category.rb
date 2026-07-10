class Category < ApplicationRecord
  has_many :products, dependent: :nullify

  validates :name, presence: true, uniqueness: true
  validates :slug, presence: true, uniqueness: true

  before_validation :generate_slug

  scope :active,   -> { where(active: true) }
  scope :ordered,  -> { order(:position, :name) }

  private

  def generate_slug
    self.slug = name.to_s.parameterize if slug.blank?
  end
end
