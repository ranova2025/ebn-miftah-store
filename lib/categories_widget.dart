import 'package:flutter/material.dart';

class CategoriesWidget extends StatelessWidget {
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const CategoriesWidget(
      {super.key,
      required this.selectedCategory,
      required this.onCategorySelected});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> categories = [
      {'name': 'الكل', 'icon': Icons.grid_view_rounded},
      {'name': 'الملابس', 'icon': Icons.checkroom},
      {'name': 'الأحذية', 'icon': Icons.directions_run},
      {'name': 'الإكسسوارات', 'icon': Icons.watch},
      {'name': 'أدوات التجميل', 'icon': Icons.face_retouching_natural},
      {'name': 'الشنط والحقائب', 'icon': Icons.shopping_bag},
      {'name': 'المواد المنزلية', 'icon': Icons.home_work},
      {'name': 'المفروشات', 'icon': Icons.weekend},
      {'name': 'المكتبية والقرطاسية', 'icon': Icons.menu_book},
      {'name': 'الألعاب', 'icon': Icons.sports_esports},
      {'name': 'الإلكترونيات', 'icon': Icons.memory},
      {'name': 'الساعات والاكسسوارات', 'icon': Icons.watch_later},
      {'name': 'الكهرباء والطاقة', 'icon': Icons.electric_bolt},
      {'name': 'مواد البناء', 'icon': Icons.foundation},
      {'name': 'سباكة ومواد صحية', 'icon': Icons.plumbing},
      {'name': 'معدات وأدوات ورش', 'icon': Icons.build},
      {'name': 'الطلاء والرنج', 'icon': Icons.format_paint},
      {'name': 'البلاط والسيراميك', 'icon': Icons.grid_on},
    ];

    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          bool isSelected = selectedCategory == cat['name'];
          return GestureDetector(
            onTap: () => onCategorySelected(cat['name']),
            child: Container(
              width: 80,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF0D47A1) : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                    color: isSelected ? Colors.blue : Colors.grey.shade300),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(cat['icon'],
                      color:
                          isSelected ? Colors.white : const Color(0xFF0D47A1)),
                  const SizedBox(height: 5),
                  Text(cat['name'],
                      style: TextStyle(
                          fontSize: 9,
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
