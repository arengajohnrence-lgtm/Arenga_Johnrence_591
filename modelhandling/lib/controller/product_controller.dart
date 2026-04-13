import 'package:modelhandling/Model/product_model.dart';
import 'package:modelhandling/Model/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

class ProductController {
  final supabase = Supabase.instance.client;
  // Get all products
  Future<List<Product>> getProducts() async {
    final data = await supabase.from('products').select();
    final list = (data as List).cast<Map<String, dynamic>>();
    return list.map((item) => Product.fromMap(item)).toList();
  }

  // Add product
  Future<void> addProduct(Product product) async {
    await supabase.from('products').insert(product.toMap());
  }

  // Delete product
  Future<void> deleteProduct(int id) async {
    await supabase.from('products').delete().eq('id', id);
  }

  double calculateTotal(List<Product> products) {
    double total = 0;
    for (var product in products) {
      total += product.price * product.quantity;
    }
    return total;
  }
  int countTotalItems(List<Product> products) {
    int count = 0;
    for (var product in products) {
      count += product.quantity;
    }
    return count;
  }
  
}