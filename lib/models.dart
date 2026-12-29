class Category {
  Category({required this.id, required this.name, this.imageUrl});
  final int id;
  final String name;
  final String? imageUrl;

  factory Category.fromMap(Map<String, dynamic> m) => Category(
        id: m['id'] as int,
        name: m['name'] as String,
        imageUrl: m['image_url'] as String?,
      );
}

class BannerItem {
  BannerItem({required this.id, required this.title, this.imageUrl});
  final int id;
  final String title;
  final String? imageUrl;

  factory BannerItem.fromMap(Map<String, dynamic> m) => BannerItem(
        id: m['id'] as int,
        title: m['title'] as String,
        imageUrl: m['image_url'] as String?,
      );
}

class Product {
  Product({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.description,
    required this.price,
    required this.status,
    this.categoryId,
    this.size,
    this.condition,
    this.imageUrl,
    this.categoryName,
    this.sellerName,
  });

  final int id;
  final String sellerId;
  final int? categoryId;
  final String title;
  final String description;
  final int price;
  final String? size;
  final String? condition;
  final String? imageUrl;
  final String status;
  final String? categoryName;
  final String? sellerName;

  bool get isSold => status == 'sold';

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: m['id'] as int,
        sellerId: m['seller_id'] as String,
        categoryId: m['category_id'] as int?,
        title: m['title'] as String,
        description: (m['description'] ?? '') as String,
        price: m['price'] as int,
        size: m['size'] as String?,
        condition: m['condition'] as String?,
        imageUrl: m['image_url'] as String?,
        status: m['status'] as String,
        categoryName: (m['categories'] as Map?)?['name'] as String?,
        sellerName: (m['profiles'] as Map?)?['name'] as String?,
      );
}

class CartItem {
  CartItem({required this.id, required this.product});
  final int id;
  final Product product;

  factory CartItem.fromMap(Map<String, dynamic> m) => CartItem(
        id: m['id'] as int,
        product: Product.fromMap(Map<String, dynamic>.from(m['products'] as Map)),
      );
}

class OrderItem {
  OrderItem({
    required this.id,
    required this.title,
    required this.price,
    this.imageUrl,
  });
  final int id;
  final String title;
  final int price;
  final String? imageUrl;

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(
        id: m['id'] as int,
        title: m['title'] as String,
        price: m['price'] as int,
        imageUrl: m['image_url'] as String?,
      );
}

class AppOrder {
  AppOrder({
    required this.id,
    required this.buyerId,
    required this.total,
    required this.address,
    required this.status,
    required this.createdAt,
    required this.items,
    this.buyerName,
    this.paymentProof,
    this.paymentMethod,
  });

  final int id;
  final String buyerId;
  final String? buyerName;
  final int total;
  final String address;
  final String status;
  final String? paymentProof;
  final String? paymentMethod;
  final DateTime createdAt;
  final List<OrderItem> items;

  factory AppOrder.fromMap(Map<String, dynamic> m) => AppOrder(
        id: m['id'] as int,
        buyerId: m['buyer_id'] as String,
        buyerName: (m['profiles'] as Map?)?['name'] as String?,
        total: m['total'] as int,
        address: m['address'] as String,
        status: m['status'] as String,
        paymentProof: m['payment_proof'] as String?,
        paymentMethod: m['payment_method'] as String?,
        createdAt: DateTime.parse(m['created_at'] as String),
        items: ((m['order_items'] as List?) ?? [])
            .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

/// Barang terjual milik seorang penjual (dari tabel order_items).
class SaleItem {
  SaleItem({
    required this.title,
    required this.price,
    required this.orderStatus,
    required this.createdAt,
    this.imageUrl,
  });
  final String title;
  final int price;
  final String orderStatus;
  final DateTime createdAt;
  final String? imageUrl;

  factory SaleItem.fromMap(Map<String, dynamic> m) {
    final o = Map<String, dynamic>.from(m['orders'] as Map);
    return SaleItem(
      title: m['title'] as String,
      price: m['price'] as int,
      imageUrl: m['image_url'] as String?,
      orderStatus: o['status'] as String,
      createdAt: DateTime.parse(o['created_at'] as String),
    );
  }
}
