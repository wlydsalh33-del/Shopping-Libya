import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase data access. Keep Row Level Security enabled on every table.
class ShoppingBackend {
  ShoppingBackend._();
  static SupabaseClient get client => Supabase.instance.client;

  static Future<List<Map<String, dynamic>>> loadApprovedStores() async {
    final rows = await client.from('stores').select()
        .eq('is_approved', true).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  static Future<List<Map<String, dynamic>>> loadAvailableProducts() async {
    final rows = await client.from('products')
        .select('*, stores(name, city)')
        .eq('is_available', true)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  static Future<void> submitOrder({
    required String storeId,
    required String customerName,
    required String customerPhone,
    required String deliveryAddress,
    required num total,
    required List<Map<String, dynamic>> items,
  }) async {
    final user = client.auth.currentUser;
    if (user == null) throw StateError('يجب تسجيل الدخول قبل إرسال الطلب');
    final order = await client.from('orders').insert({
      'customer_id': user.id,
      'store_id': storeId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'delivery_address': deliveryAddress,
      'total': total,
    }).select('id').single();

    await client.from('order_items').insert(items.map((item) => {
      'order_id': order['id'],
      'product_id': item['product_id'],
      'product_name': item['product_name'],
      'unit_price': item['unit_price'],
      'quantity': item['quantity'],
    }).toList());
  }
}
