import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BannerWidget extends StatefulWidget {
  const BannerWidget({super.key});

  @override
  State<BannerWidget> createState() => _BannerWidgetState();
}

class _BannerWidgetState extends State<BannerWidget> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // مؤقت للتحريك التلقائي كل 4 ثوانٍ
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_pageController.hasClients) {
        _currentPage++;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 900), // حركة ناعمة وسلسة
          curve: Curves.fastOutSlowIn,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      // جلب بيانات البنرات من جدول 'banners' في Supabase
      future: Supabase.instance.client
          .from('banners')
          .select()
          .order('created_at', ascending: false) // جلب الأحدث أولاً
          .limit(8), // جلب حتى 8 بنرات حصرية
      builder: (context, snapshot) {
        // حالة التحميل
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        // حالة الخطأ أو لا توجد بيانات
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox
              .shrink(); // إخفاء البنر تماماً إذا لم تكن هناك صور
        }

        final banners = snapshot.data!;

        return Column(
          children: [
            SizedBox(
              height: 180, // ارتفاع مناسب للبنرات العريضة لزبائن المهرة
              child: PageView.builder(
                controller: _pageController,
                // تمرير لا نهائي
                itemBuilder: (context, index) {
                  final item = banners[index % banners.length];
                  return Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.network(
                        item['image_url'],
                        fit: BoxFit.cover, // لجعل الصورة تملأ الإطار بالكامل
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.broken_image,
                              color: Colors.grey, size: 50),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // نقاط المؤشر (Dots Indicator) لمعرفة عدد العروض
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(banners.length, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  height: 8,
                  width: (_currentPage % banners.length) == index ? 20 : 8,
                  decoration: BoxDecoration(
                    color: (_currentPage % banners.length) == index
                        ? const Color(0xFF0D47A1) // الأزرق الرسمي لـ "بن مفتاح"
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}
