class Product {
  final String id;
  final String name;
  final String image;
  final double price;
  final String description;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.description,
    this.category = 'Fashion',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'price': price,
      'description': description,
      'category': category,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      image: map['image'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      description: map['description'] ?? '',
      category: map['category'] ?? 'Fashion',
    );
  }
}

// Dummy Data
final List<Product> dummyProducts = [
  Product(
    id: '1',
    name: 'Floral Summer Dress',
    image:
        'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?q=80&w=1000&auto=format&fit=crop',
    price: 4500,
    description:
        'A beautiful floral summer dress perfect for sunny days. Made from breathable cotton fabric.',
    category: 'Dresses',
  ),
  Product(
    id: '2',
    name: 'Elegant Evening Gown',
    image:
        'https://images.unsplash.com/photo-1566174053879-31528523f8ae?q=80&w=1000&auto=format&fit=crop',
    price: 12500,
    description:
        'Make a statement with this elegant evening gown. Silky smooth texture with a flattering fit.',
    category: 'Gowns',
  ),
  Product(
    id: '3',
    name: 'Casual Denim Jacket',
    image:
        'https://images.unsplash.com/photo-1544642899-f0d6e5f6ed6a?q=80&w=1000&auto=format&fit=crop',
    price: 7800,
    description:
        'Versatile denim jacket that pairs perfectly with any outfit. Durable and stylish.',
    category: 'Outerwear',
  ),
  Product(
    id: '4',
    name: 'Silk Blouse - Rose',
    image:
        'https://images.unsplash.com/photo-1551163943-3f6a855d1153?q=80&w=1000&auto=format&fit=crop',
    price: 3200,
    description:
        'Soft silk blouse in a delicate rose pink. Ideal for office or casual outings.',
    category: 'Tops',
  ),
  Product(
    id: '5',
    name: 'Classic White Sneakers',
    image:
        'https://images.unsplash.com/photo-1549298916-b41d501d3772?q=80&w=1000&auto=format&fit=crop',
    price: 5900,
    description:
        'Essential white sneakers for every wardrobe. Comfortable and timeless.',
    category: 'Shoes',
  ),
  Product(
    id: '6',
    name: 'Boho Chic Skirt',
    image:
        'https://images.unsplash.com/photo-1583337130417-3346a1be7dee?q=80&w=1000&auto=format&fit=crop',
    price: 4200,
    description:
        'Flowy boho skirt with intricate patterns. Perfect for a relaxed, artistic look.',
    category: 'Skirts',
  ),
  Product(
    id: '7',
    name: 'Leather Crossbody Bag',
    image:
        'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?q=80&w=1000&auto=format&fit=crop',
    price: 8500,
    description:
        'Premium leather crossbody bag with multiple compartments. Stylish and functional.',
    category: 'Bags',
  ),
  Product(
    id: '8',
    name: 'Gold Hoop Earrings',
    image:
        'https://images.unsplash.com/photo-1535632066927-ab7c9ab60908?q=80&w=1000&auto=format&fit=crop',
    price: 1500,
    description:
        'Classic 14k gold-plated hoop earrings. A must-have accessory for any occasion.',
    category: 'Jewelry',
  ),
  Product(
    id: '9',
    name: 'Velvet Party Dress',
    image:
        'https://images.unsplash.com/photo-1595777457583-95e059d581b8?q=80&w=1000&auto=format&fit=crop',
    price: 9800,
    description:
        'Luxurious velvet dress for your next big party. Features a deep V-neck and elegant drapes.',
    category: 'Dresses',
  ),
  Product(
    id: '10',
    name: 'High-Waist Skinny Jeans',
    image:
        'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?q=80&w=1000&auto=format&fit=crop',
    price: 6400,
    description:
        'Stretchy high-waist skinny jeans that provide a perfect fit and all-day comfort.',
    category: 'Pants',
  ),
  Product(
    id: '11',
    name: 'Striped Cotton Tee',
    image:
        'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?q=80&w=1000&auto=format&fit=crop',
    price: 2400,
    description:
        'Casual striped tee made from 100% organic cotton. Soft and breathable.',
    category: 'Tops',
  ),
  Product(
    id: '12',
    name: 'Ankle Strap Heels',
    image:
        'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?q=80&w=1000&auto=format&fit=crop',
    price: 7200,
    description:
        'Sleek ankle strap heels in nude. Perfect for both formal and semi-formal events.',
    category: 'Shoes',
  ),
  Product(
    id: '13',
    name: 'Oversized Knit Sweater',
    image:
        'https://images.unsplash.com/photo-1576566588028-4147f3842f27?q=80&w=1000&auto=format&fit=crop',
    price: 5500,
    description:
        'Cozy oversized knit sweater for chilly days. Features a stylish cable-knit pattern.',
    category: 'Outerwear',
  ),
  Product(
    id: '14',
    name: 'Bangles',
    image:
        'https://images.unsplash.com/photo-1566150905458-1bf1fd15dcb1?q=80&w=1000&auto=format&fit=crop',
    price: 1500,
    description:
        'Stylish bangles with elegant design, perfect for any occasion.',
    category: 'Bangles',
  ),
  Product(
    id: '15',
    name: 'Pearl Necklace Set',
    image:
        'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?q=80&w=1000&auto=format&fit=crop',
    price: 3500,
    description:
        'Elegant pearl necklace with matching earrings. Timeless beauty for any lady.',
    category: 'Jewelry',
  ),
  Product(
    id: '16',
    name: 'Lace Trim Cami',
    image:
        'https://images.unsplash.com/photo-1503342217505-b0a15ec3261c?q=80&w=1000&auto=format&fit=crop',
    price: 2800,
    description:
        'Delicate lace trim camisole. Great for layering or wearing on its own during summer.',
    category: 'Tops',
  ),
];
