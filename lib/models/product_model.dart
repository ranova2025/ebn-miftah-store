class Product {
  final String id;
  final String name;
  final String price;
  final String image;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.category,
  });

  // تحويل البيانات من Firebase (JSON) إلى كائن (Object)
  factory Product.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Product(
      id: documentId,
      name: data['name'] ?? 'منتج غير معروف',
      price: data['price'] ?? '0.0',
      image: data['image'] ?? 'https://via.placeholder.com/150',
      category: data['category'] ?? 'عام',
    );
  }
}
