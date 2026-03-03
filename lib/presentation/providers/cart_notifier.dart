import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../core/mixins/validation_mixin.dart';
import '../../core/providers/isar_provider.dart';
import '../../data/models/product_model.dart';
import '../../data/models/isar_cart_item.dart';
import '../../domain/entities/cart_item.dart';

// ============================================
// STATE
// ============================================
/// CartState - Immutable state object for shopping cart
/// 
/// Holds the current state of the shopping cart including items, selected products,
/// and loading status. All mutations create new instances to ensure immutability.
class CartState {
  final List<CartItem> items;
  final Set<String> selectedProductIds;
  final bool isLoading;

  const CartState({
    this.items = const [],
    this.selectedProductIds = const {},
    this.isLoading = true,
  });

  CartState copyWith({
    List<CartItem>? items,
    Set<String>? selectedProductIds,
    bool? isLoading,
  }) {
    return CartState(
      items: items ?? this.items,
      selectedProductIds: selectedProductIds ?? this.selectedProductIds,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  // ============================================
  // COMPUTED PROPERTIES (Getters for UI)
  // ============================================
  
  int get totalQuantity {
    if (items.isEmpty) return 0;
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    if (items.isEmpty) return 0;
    final selectedItems = items.where(
      (item) => selectedProductIds.contains(item.product.id),
    );
    return selectedItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  int get itemCount => items.length;

  bool get isEmpty => items.isEmpty;

  bool isProductSelected(String productId) =>
      selectedProductIds.contains(productId);

  bool isInCart(String productId) {
    return items.any((item) => item.product.id == productId);
  }

  int getQuantity(String productId) {
    var item = items.where((item) => item.product.id == productId).firstOrNull;
    return item?.quantity ?? 0;
  }
}

// ============================================
// NOTIFIER
// ============================================
/// CartNotifier - Manages shopping cart state with Isar persistence


class CartNotifier extends Notifier<CartState> with ValidationMixin {
  late final Isar _isar;

  @override
  CartState build() {
    _isar = ref.read(isarProvider);

    try {
      // ✅ KEY POINT: Load synchronously from Isar during initialization
      // This ensures state is set ONCE and NEVER gets overridden by async operations
      final isarItems = _isar.isarCartItems.where().findAllSync();
      final items = isarItems.map((e) => e.toDomain()).toList();

      debugPrint('[CartNotifier] Initialized with ${items.length} items from Isar');
      return CartState(items: items, isLoading: false);
    } catch (e) {
      debugPrint('[CartNotifier] Error loading cart from Isar: $e');
      return const CartState(isLoading: false);
    }
  }


  void _saveCart() {
    try {
      final itemsToSave = state.items
          .map((item) => IsarCartItem.fromDomain(item))
          .toList();

      _isar.writeTxnSync(() {
        // Clear old items and insert new ones in a single atomic operation
        _isar.isarCartItems.clearSync();
        _isar.isarCartItems.putAllSync(itemsToSave);
      });
      
      debugPrint('[CartNotifier] Saved ${itemsToSave.length} items to Isar');
    } catch (e) {
      debugPrint('[CartNotifier] Error saving cart to Isar: $e');
    }
  }

  /// Adds a product to cart or increments quantity if already present
  void addToCart(ProductModel product) {
    // ✅ Clone list for true immutability
    final currentItems = List<CartItem>.from(state.items);
    final index = currentItems.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index != -1) {
      // Product exists - increment quantity
      final item = currentItems[index];
      if (isValidQuantity(item.quantity + 1)) {
        currentItems[index] = item.copyWith(quantity: item.quantity + 1);
        debugPrint('[CartNotifier] Incremented quantity for ${product.id}');
      }
    } else {
      // New product - add to cart
      currentItems.add(CartItem(product: product));
      debugPrint('[CartNotifier] Added ${product.id} to cart');
    }

    state = state.copyWith(items: currentItems);
    _saveCart();
  }

  /// Removes a product from cart
  void removeFromCart(String productId) {
    // ✅ Clone both list and set for immutability
    final currentItems = List<CartItem>.from(state.items);
    currentItems.removeWhere((item) => item.product.id == productId);

    final currentSelected = Set<String>.from(state.selectedProductIds);
    currentSelected.remove(productId);

    state = state.copyWith(
      items: currentItems,
      selectedProductIds: currentSelected,
    );
    debugPrint('[CartNotifier] Removed $productId from cart');
    _saveCart();
  }

  /// Increments product quantity in cart
  void incrementQuantity(String productId) {
    final currentItems = List<CartItem>.from(state.items);
    final index = currentItems.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index != -1) {
      final item = currentItems[index];
      if (isValidQuantity(item.quantity + 1)) {
        currentItems[index] = item.copyWith(quantity: item.quantity + 1);
        state = state.copyWith(items: currentItems);
        debugPrint('[CartNotifier] Incremented $productId: ${item.quantity} → ${item.quantity + 1}');
        _saveCart();
      }
    }
  }

  /// Decrements product quantity in cart
  /// Removes product if quantity would be 0
  void decrementQuantity(String productId) {
    final currentItems = List<CartItem>.from(state.items);
    final index = currentItems.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index != -1) {
      final item = currentItems[index];
      if (item.quantity > 1) {
        currentItems[index] = item.copyWith(quantity: item.quantity - 1);
        state = state.copyWith(items: currentItems);
        debugPrint('[CartNotifier] Decremented $productId: ${item.quantity} → ${item.quantity - 1}');
        _saveCart();
      } else {
        removeFromCart(productId);
      }
    }
  }

  /// Toggles product selection for bulk operations (delete, checkout, etc.)
  void toggleSelectProduct(String productId) {
    final currentSelected = Set<String>.from(state.selectedProductIds);
    if (currentSelected.contains(productId)) {
      currentSelected.remove(productId);
      debugPrint('[CartNotifier] Deselected $productId');
    } else {
      currentSelected.add(productId);
      debugPrint('[CartNotifier] Selected $productId');
    }
    state = state.copyWith(selectedProductIds: currentSelected);
  }

  /// Clears entire cart
  void clearCart() {
    state = state.copyWith(items: [], selectedProductIds: {});
    debugPrint('[CartNotifier] Cart cleared');
    _saveCart();
  }
}

// ============================================
// PROVIDER
// ============================================
/// Global cart provider using Riverpod's NotifierProvider
/// 
/// UI widgets access the cart like this:
/// ```dart
/// final cartState = ref.watch(cartProvider);
/// ref.read(cartProvider.notifier).addToCart(product);
/// ```
/// 
/// ADVANTAGES:
/// - UI stays responsive because persistence is synchronous
/// - State is always consistent with database
/// - Easy to test without mocking complex async operations
/// - No loading screens or stale UI states
final cartProvider = NotifierProvider<CartNotifier, CartState>(() {
  return CartNotifier();
});

