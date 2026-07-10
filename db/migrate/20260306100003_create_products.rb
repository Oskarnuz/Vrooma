class CreateProducts < ActiveRecord::Migration[7.2]
  def change
    create_table :products do |t|
      t.references :category, null: true, foreign_key: true
      t.string  :name,        null: false
      t.string  :slug,        null: false
      t.text    :description
      t.integer :price,       null: false, default: 0   # COP pesos
      t.integer :stock,       null: false, default: 0
      t.boolean :active,      null: false, default: true
      t.boolean :featured,    null: false, default: false
      t.integer :position,    default: 0

      t.timestamps
    end

    add_index :products, :slug, unique: true
    add_index :products, :active
    add_index :products, :featured
  end
end
