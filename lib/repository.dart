import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

SupabaseClient get sb => Supabase.instance.client;

/// Seluruh akses ke Supabase (Auth, Database, Storage) dikumpulkan di sini
/// supaya layar (UI) tidak berisi query langsung.
class Repo {
  Repo._();

  static String? get uid => sb.auth.currentUser?.id;

  // ---------------------------------------------------------------- Auth
  static Future<AuthResponse> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      sb.auth.signUp(email: email, password: password, data: {'name': name});

  static Future<AuthResponse> signIn(String email, String password) =>
      sb.auth.signInWithPassword(email: email, password: password);

  static Future<void> signOut() => sb.auth.signOut();

  static Future<Map<String, dynamic>?> myProfile() async {
    final id = uid;
    if (id == null) return null;
    return sb.from('profiles').select().eq('id', id).maybeSingle();
  }

  static Future<void> updateName(String name) async {
    await sb.from('profiles').update({'name': name}).eq('id', uid!);
  }

  // ------------------------------------------------------------- Storage
  /// Mengunggah gambar. Bucket publik mengembalikan URL publik,
  /// bucket `payments` (privat) mengembalikan path file.
  static Future<String> uploadImage({
    required String bucket,
    required String folder,
    required XFile file,
  }) async {
    final bytes = await file.readAsBytes();
    final dot = file.name.lastIndexOf('.');
    var ext = dot >= 0 ? file.name.substring(dot + 1).toLowerCase() : 'jpg';
    if (!const ['jpg', 'jpeg', 'png', 'webp'].contains(ext)) ext = 'jpg';
    final path = '$folder/${DateTime.now().millisecondsSinceEpoch}.$ext';
    await sb.storage.from(bucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: 'image/${ext == 'jpg' ? 'jpeg' : ext}',
          ),
        );
    return bucket == 'payments'
        ? path
        : sb.storage.from(bucket).getPublicUrl(path);
  }

  static Future<String> proofUrl(String path) =>
      sb.storage.from('payments').createSignedUrl(path, 3600);

  // ---------------------------------------------------------- Categories
  static Future<List<Category>> categories() async {
    final rows = await sb.from('categories').select().order('name');
    return rows.map(Category.fromMap).toList();
  }

  static Future<void> saveCategory({
    int? id,
    required String name,
    String? imageUrl,
  }) async {
    final data = {'name': name, 'image_url': imageUrl};
    if (id == null) {
      await sb.from('categories').insert(data);
    } else {
      await sb.from('categories').update(data).eq('id', id);
    }
  }

  static Future<void> deleteCategory(int id) async {
    await sb.from('categories').delete().eq('id', id);
  }

  // ------------------------------------------------------------- Banners
  static Future<List<BannerItem>> banners() async {
    final rows = await sb.from('banners').select().order('id', ascending: false);
    return rows.map(BannerItem.fromMap).toList();
  }

  static Future<void> saveBanner({
    int? id,
    required String title,
    String? imageUrl,
  }) async {
    final data = {'title': title, 'image_url': imageUrl};
    if (id == null) {
      await sb.from('banners').insert(data);
    } else {
      await sb.from('banners').update(data).eq('id', id);
    }
  }

  static Future<void> deleteBanner(int id) async {
    await sb.from('banners').delete().eq('id', id);
  }

  // ------------------------------------------------------------ Products
  static const _productSelect =
      '*, categories(name), profiles!products_seller_id_fkey(name)';

  static Future<List<Product>> products({
    int? categoryId,
    String? query,
    String? sellerId,
    bool onlyActive = true,
    int? limit,
  }) async {
    var f = sb.from('products').select(_productSelect);
    if (onlyActive) f = f.eq('status', 'active');
    if (categoryId != null) f = f.eq('category_id', categoryId);
    if (sellerId != null) f = f.eq('seller_id', sellerId);
    if (query != null && query.trim().isNotEmpty) {
      f = f.ilike('title', '%${query.trim()}%');
    }
    var t = f.order('created_at', ascending: false);
    if (limit != null) t = t.limit(limit);
    final rows = await t;
    return rows.map(Product.fromMap).toList();
  }

  static Future<Product> product(int id) async {
    final row = await sb.from('products').select(_productSelect).eq('id', id).single();
    return Product.fromMap(row);
  }

  static Future<void> saveProduct({int? id, required Map<String, dynamic> data}) async {
    if (id == null) {
      await sb.from('products').insert(data);
    } else {
      await sb.from('products').update(data).eq('id', id);
    }
  }

  static Future<void> deleteProduct(int id) async {
    await sb.from('products').delete().eq('id', id);
  }

  // ---------------------------------------------------------------- Cart
  static Future<List<CartItem>> cart() async {
    final rows = await sb
        .from('cart_items')
        .select('id, products(*, profiles!products_seller_id_fkey(name))')
        .order('created_at');
    return rows.map(CartItem.fromMap).toList();
  }

  static Future<int> cartCount() async {
    if (uid == null) return 0;
    final rows = await sb.from('cart_items').select('id');
    return rows.length;
  }

  static Future<void> addToCart(int productId) async {
    await sb.from('cart_items').upsert(
      {'product_id': productId},
      onConflict: 'user_id,product_id',
      ignoreDuplicates: true,
    );
  }

  static Future<void> removeFromCart(int cartItemId) async {
    await sb.from('cart_items').delete().eq('id', cartItemId);
  }

  // -------------------------------------------------------------- Orders
  static const _orderSelect =
      '*, profiles!orders_buyer_id_fkey(name), order_items(*)';

  static Future<int> checkout(String address) async {
    final r = await sb.rpc('checkout', params: {'p_address': address});
    return (r as num).toInt();
  }

  static Future<List<AppOrder>> myOrders() async {
    final rows = await sb
        .from('orders')
        .select(_orderSelect)
        .eq('buyer_id', uid!)
        .order('created_at', ascending: false);
    return rows.map(AppOrder.fromMap).toList();
  }

  /// Khusus admin: RLS hanya mengizinkan admin membaca semua pesanan.
  static Future<List<AppOrder>> allOrders() async {
    final rows = await sb
        .from('orders')
        .select(_orderSelect)
        .order('created_at', ascending: false);
    return rows.map(AppOrder.fromMap).toList();
  }

  static Future<AppOrder> orderById(int id) async {
    final row = await sb.from('orders').select(_orderSelect).eq('id', id).single();
    return AppOrder.fromMap(row);
  }

  static Future<List<SaleItem>> mySales() async {
    final rows = await sb
        .from('order_items')
        .select('*, orders(status, created_at)')
        .eq('seller_id', uid!)
        .order('id', ascending: false);
    return rows.map(SaleItem.fromMap).toList();
  }

  static Future<void> submitPayment(int orderId, String proofPath) async {
    await sb.rpc('submit_payment', params: {'p_order': orderId, 'p_proof': proofPath});
  }

  static Future<void> confirmQrisPayment(int orderId) async {
    await sb.rpc('confirm_qris_payment', params: {'p_order': orderId});
  }

  static Future<void> cancelOrder(int orderId) async {
    await sb.rpc('cancel_order', params: {'p_order': orderId});
  }

  static Future<void> setOrderStatus(int id, String status) async {
    if (status == 'dibatalkan') {
      await cancelOrder(id);
    } else {
      await sb.from('orders').update({'status': status}).eq('id', id);
    }
  }
}
