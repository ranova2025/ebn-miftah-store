import 'package:flutter/material.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // جلب قائمة الصور أو استخدام الصورة الرئيسية إذا كانت القائمة فارغة
    List<dynamic> allImages =
        product['images'] != null && product['images'].isNotEmpty
            ? product['images']
            : [product['image_url']];

    return Scaffold(
      appBar: AppBar(
        title: Text(product['name'] ?? 'تفاصيل المنتج'),
        actions: [
          IconButton(
              icon: const Icon(Icons.shopping_cart_outlined), onPressed: () {})
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // معرض الصور (Carousel) - يعرض حتى 10 صور
            SizedBox(
              height: 300,
              child: PageView.builder(
                itemCount: allImages.length,
                itemBuilder: (context, index) =>
                    Image.network(allImages[index], fit: BoxFit.cover),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product['name'] ?? '',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("${product['price']} ر.ي",
                      style: const TextStyle(
                          fontSize: 20,
                          color: Color(0xFF0D47A1),
                          fontWeight: FontWeight.bold)),
                  const Divider(height: 30),
                  const Text("المواصفات:",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(product['specs'] ?? 'لا توجد مواصفات متوفرة حالياً'),
                  const SizedBox(height: 20),
                  // زر عربة التسوق
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text("إضافة إلى العربة"),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D47A1),
                          foregroundColor: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
