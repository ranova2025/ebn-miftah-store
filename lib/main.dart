import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';

import 'categories_widget.dart';
import 'banner_widget.dart';
import 'login_screen.dart';

// مدير العربة البسيط
class CartProvider {
  static List<Map<String, dynamic>> items = [];
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://vpbilkdynqshjmjairdo.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZwYmlsa2R5bnFzaGptamFpcmRvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzI5MDQ3NTYsImV4cCI6MjA4ODQ4MDc1Nn0.0JiIbfjWXAVP93ulmLV1To9GicIzNIckph4_NFto5B4',
  );
  runApp(const EbnMeftahApp());
}

class EbnMeftahApp extends StatelessWidget {
  const EbnMeftahApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'متجر بن مفتاح',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate
      ],
      supportedLocales: const [Locale('ar', 'YE')],
      locale: const Locale('ar', 'YE'),
      theme: ThemeData(
          primaryColor: const Color(0xFF0D47A1),
          textTheme: GoogleFonts.tajawalTextTheme()),
      home: const MainLayout(),
    );
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});
  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;
  String selectedCategory = 'الكل';

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildHome(),
      const Center(child: Text("صفحة الأقسام")),
      const CartScreen(), // العربة والسجل
      const LoginScreen(), // الحساب
    ];

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D47A1),
        iconTheme: const IconThemeData(color: Colors.white),
        title:
            const Text("متجر بن مفتاح", style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () => setState(() => _currentIndex = 2)),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: const Color(0xFF0D47A1),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "الرئيسية"),
          BottomNavigationBarItem(
              icon: Icon(Icons.grid_view), label: "الأقسام"),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag), label: "طلباتي"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "حسابي"),
        ],
      ),
    );
  }

  Widget _buildHome() {
    return Column(
      children: [
        CategoriesWidget(
            selectedCategory: selectedCategory,
            onCategorySelected: (cat) =>
                setState(() => selectedCategory = cat)),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const BannerWidget(),
                Padding(
                    padding: const EdgeInsets.all(15),
                    child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                            selectedCategory == 'الكل'
                                ? "العروض الحصرية"
                                : "قسم $selectedCategory",
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)))),
                ProductsGrid(categoryFilter: selectedCategory),
                const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                        "صممت بواسطة RANOVA Group\nجميع الحقوق محفوظة 2026",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 11))),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// --- العربة والسجل ---
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
              labelColor: Color(0xFF0D47A1),
              tabs: [Tab(text: "العربة"), Tab(text: "سجل الطلبات")]),
          Expanded(
            child: TabBarView(
              children: [
                ListView.builder(
                  itemCount: CartProvider.items.length,
                  itemBuilder: (context, i) => ListTile(
                    leading: Image.network(CartProvider.items[i]['image_url'],
                        width: 40),
                    title: Text(CartProvider.items[i]['name']),
                    trailing: Text("${CartProvider.items[i]['price']} ر.ي"),
                  ),
                ),
                const Center(child: Text("السجل فارغ")),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- عرض المنتجات وتفاصيلها ---
class ProductsGrid extends StatelessWidget {
  final String categoryFilter;
  const ProductsGrid({super.key, required this.categoryFilter});

  @override
  Widget build(BuildContext context) {
    var query = Supabase.instance.client.from('products').select();
    if (categoryFilter != 'الكل') query = query.eq('category', categoryFilter);

    return FutureBuilder(
      future: query,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();
        final products = snapshot.data as List;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(10),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.8,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10),
          itemCount: products.length,
          itemBuilder: (context, i) => InkWell(
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        ProductDetailsScreen(product: products[i]))),
            child: Card(
              child: Column(children: [
                Expanded(child: Image.network(products[i]['image_url'] ?? '')),
                Text(products[i]['name'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text("${products[i]['price']} ر.ي"),
              ]),
            ),
          ),
        );
      },
    );
  }
}

class ProductDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // إصلاح منطق جلب الصور:
    // 1. نتحقق من وجود قائمة صور 'images' وأنها ليست فارغة
    // 2. إذا لم توجد، نستخدم الصورة الرئيسية 'image_url' في قائمة واحدة
    List<String> images = [];

    if (product['images'] != null &&
        product['images'] is List &&
        (product['images'] as List).isNotEmpty) {
      images = List<String>.from(product['images']);
    } else if (product['image_url'] != null &&
        product['image_url'].toString().isNotEmpty) {
      images = [product['image_url'].toString()];
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(product['name'] ?? 'تفاصيل المنتج'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0D47A1),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // عرض الصور بنظام PageView (سحب عرضي)
            if (images.isNotEmpty)
              SizedBox(
                height: 350,
                width: double.infinity,
                child: PageView.builder(
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return Image.network(
                      images[index],
                      fit: BoxFit.contain,
                      // إضافة مؤشر تحميل في حال تأخرت الصورة
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      // عرض أيقونة خطأ في حال فشل الرابط
                      errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.broken_image,
                          size: 100,
                          color: Colors.grey),
                    );
                  },
                ),
              )
            else
              const SizedBox(
                height: 300,
                child: Center(
                    child: Icon(Icons.image_not_supported,
                        size: 100, color: Colors.grey)),
              ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'] ?? 'بدون اسم',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "${product['price']} ر.ي",
                    style: const TextStyle(
                        fontSize: 22,
                        color: Color(0xFF0D47A1),
                        fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 40),
                  const Text(
                    "المواصفات والوصف:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product['specs'] ??
                        product['description'] ??
                        'لا توجد مواصفات فنية متوفرة حالياً.',
                    style: const TextStyle(
                        fontSize: 16, height: 1.5, color: Colors.black87),
                  ),
                  const SizedBox(height: 100), // مساحة للأزرار في الأسفل
                ],
              ),
            ),
          ],
        ),
      ),
      // أزرار ثابتة في الأسفل (العربة والواتساب)
      bottomSheet: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  final message = "السلام عليكم، أريد طلب: ${product['name']}";
                  launchUrl(Uri.parse(
                      "https://wa.me/967780170580?text=${Uri.encodeComponent(message)}"));
                },
                icon: const Icon(Icons.chat, color: Colors.white),
                label: const Text("طلب عبر واتساب",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 15)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  CartProvider.items.add(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("تمت الإضافة للعربة")));
                },
                icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
                label: const Text("إضافة للعربة",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    padding: const EdgeInsets.symmetric(vertical: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});
  @override
  Widget build(BuildContext context) {
    return Drawer(
        child: Column(children: [
      const UserAccountsDrawerHeader(
          decoration: BoxDecoration(color: Color(0xFF0D47A1)),
          accountName: Text("متجر بن مفتاح"),
          accountEmail: Text("المهرة")),
      ListTile(
          leading: const Icon(Icons.login),
          title: const Text("دخول"),
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const LoginScreen()))),
      const Spacer(),
      const Text("صممت بواسطة RANOVA Group 2026",
          style: TextStyle(fontSize: 10, color: Colors.grey)),
      const SizedBox(height: 10),
    ]));
  }
}
