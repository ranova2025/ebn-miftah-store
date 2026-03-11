import 'package:supabase_flutter/supabase_flutter.dart';

class DatabaseService {
  final _supabase = Supabase.instance.client;

  // جلب الأقسام
  Future<List<dynamic>> getCategories() async {
    try {
      final data = await _supabase.from('categories').select();
      return data as List<dynamic>;
    } catch (e) {
      print("خطأ في جلب الأقسام: $e");
      return [];
    }
  }

  // جلب المنتجات
  Future<List<dynamic>> getProducts() async {
    try {
      final data = await _supabase.from('products').select();
      return data as List<dynamic>;
    } catch (e) {
      print("خطأ في جلب المنتجات: $e");
      return [];
    }
  }
}
