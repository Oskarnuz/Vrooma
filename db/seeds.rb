puts '🌿 Seeding Vrooma...'

# Admin user
admin = User.find_or_create_by!(email: 'admin@vrooma.co') do |u|
  u.first_name            = 'Admin'
  u.last_name             = 'Vrooma'
  u.password              = 'Admin123!'
  u.password_confirmation = 'Admin123!'
  u.role                  = :admin
end
puts "  ✓ Admin: #{admin.email} / Admin123!"

# Categories
[
  { name: 'Fundas de Cojines', position: 1 },
  { name: 'Decoración',        position: 2 },
  { name: 'Textiles',          position: 3 }
].each do |attrs|
  Category.find_or_create_by!(name: attrs[:name]) do |c|
    c.position = attrs[:position]
    c.active   = true
  end
end
puts "  ✓ #{Category.count} categorías"

cat_fundas = Category.find_by(name: 'Fundas de Cojines')

[
  { name: 'Funda Mandala Beige',        price: 45_000, stock: 20, featured: true,  description: 'Funda con bordado mandala en tonos beige y terracota. Algodón 100%, cierre invisible. 45×45 cm.' },
  { name: 'Funda Boho Macramé Natural', price: 52_000, stock: 15, featured: true,  description: 'Textura de macramé tejida a mano en hilo natural. 45×45 cm.' },
  { name: 'Funda Étnica Terracota',     price: 48_000, stock: 18, featured: true,  description: 'Diseño étnico en terracota y blanco crema, lino natural. 45×45 cm.' },
  { name: 'Funda Patchwork Tierra',     price: 58_000, stock: 10, featured: false, description: 'Patchwork en ocre, siena y crema. Cada pieza es única. 50×50 cm.' },
  { name: 'Funda Lino Crudo Minimal',   price: 42_000, stock: 25, featured: true,  description: 'Lino crudo con bordado geométrico sutil. Estilo moderno-boho. 45×45 cm.' }
].each do |attrs|
  Product.find_or_create_by!(name: attrs[:name]) do |p|
    p.description = attrs[:description]
    p.price       = attrs[:price]
    p.stock       = attrs[:stock]
    p.featured    = attrs[:featured]
    p.active      = true
    p.category    = cat_fundas
  end
end
puts "  ✓ #{Product.count} productos"

puts "\n✅ Seeds completados!"
puts "  🔑 Admin: admin@vrooma.co / Admin123!"
puts "  🌐 Tienda: http://localhost:3000"
puts "  ⚙️  Admin:  http://localhost:3000/admin"
