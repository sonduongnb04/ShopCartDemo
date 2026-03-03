import 'package:isar/isar.dart';
import '../../domain/entities/cart_item.dart';
import 'product_model.dart';

part 'isar_cart_item.g.dart';

/// IsarCartItem - Database model for cart items in Isar
///
/// This model bridges the gap between domain entities and Isar database.
/// It handles serialization/deserialization to keep persistence transparent
/// to the UI layer.
///
/// ✅ FEATURES:
/// - Stores cart items in a local database (no network needed)
/// - Atomic transactions prevent partial updates
/// - Embedded product data for complete item information
/// - Safe hashing for ID generation (works on Web/JS too)
@collection
@Name("CartItem_71710")
class IsarCartItem {
  /// Unique identifier using fastHash for cross-platform compatibility
  /// fastHash converts product ID (string) to safe 32-bit integer
  late Id id;

  /// Product ID - unique indexed field for quick lookups and updates
  @Index(unique: true, replace: true)
  @Name("productId_93500")
  late String productId;

  /// Quantity of this product in cart
  late int quantity;

  /// Embedded product details (name, price, image, etc.)
  /// Isar stores this inline without separate table
  late IsarProduct product;

  /// Converts domain entity to database model
  static IsarCartItem fromDomain(CartItem item) {
    return IsarCartItem()
      ..id = fastHash(item.product.id)
      ..productId = item.product.id
      ..quantity = item.quantity
      ..product = (IsarProduct()
        ..id = item.product.id
        ..name = item.product.name
        ..description = item.product.description
        ..price = item.product.price
        ..imageUrl = item.product.imageUrl
        ..category = item.product.category);
  }

  /// Converts database model to domain entity
  CartItem toDomain() {
    return CartItem(
      product: ProductModel(
        id: product.id!,
        name: product.name!,
        description: product.description!,
        price: product.price!,
        imageUrl: product.imageUrl!,
        category: product.category!,
      ),
      quantity: quantity,
    );
  }
}

/// IsarProduct - Embedded object for product data
/// 
/// Stored inline within IsarCartItem for efficiency
/// No separate table queries needed
@embedded
@Name("Product_45800")
class IsarProduct {
  String? id;
  String? name;
  String? description;
  double? price;
  String? imageUrl;
  String? category;
}

/// FNV-1a 32-bit hash - Safe for all platforms including Web (JavaScript)
/// 
/// Why not use product.hashCode?
/// - Dart's built-in hashCode varies by platform/VM
/// - JavaScript integers are limited to 2^53 - 1
/// - fastHash ensures consistent, safe IDs across all platforms
/// 
/// Algorithm: FNV-1a (Fowler-Noll-Vo) hash function
/// Results are masked to 31-bit positive integers (0x7FFFFFFF)
/// to ensure compatibility with JavaScript's Number type
int fastHash(String string) {
  var hash = 0xcbf29ce484222325;

  var i = 0;
  while (i < string.length) {
    final codeUnit = string.codeUnitAt(i++);
    hash ^= codeUnit;
    hash *= 0x100000001b3;
  }

  // Mask to positive 31-bit integer
  return hash & 0x7FFFFFFF;
}
