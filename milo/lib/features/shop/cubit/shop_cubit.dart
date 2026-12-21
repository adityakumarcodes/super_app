import 'package:flutter_bloc/flutter_bloc.dart';

/// Immutable cart and wishlist state for the Shop feature.
class ShopState {
  const ShopState({
    this.wishlist = const {},
    this.cart = const {},
  });

  final Set<int> wishlist;
  final Map<int, int> cart;

  bool isWishlisted(int productId) => wishlist.contains(productId);
  int quantityOf(int productId) => cart[productId] ?? 0;

  ShopState copyWith({
    Set<int>? wishlist,
    Map<int, int>? cart,
  }) => ShopState(
    wishlist: wishlist ?? this.wishlist,
    cart: cart ?? this.cart,
  );
}

/// Manages Shop wishlist and cart mutations across Shop routes.
class ShopCubit extends Cubit<ShopState> {
  ShopCubit() : super(const ShopState());

  void toggleWishlist(int productId) {
    final next = {...state.wishlist};
    if (!next.add(productId)) {
      next.remove(productId);
    }
    emit(state.copyWith(wishlist: next));
  }

  void addToCart(int productId, int quantity) {
    if (quantity <= 0) return;
    final next = {...state.cart};
    next.update(
      productId,
      (current) => current + quantity,
      ifAbsent: () => quantity,
    );
    emit(state.copyWith(cart: next));
  }

  void setQuantity(int productId, int quantity) {
    final next = {...state.cart};
    if (quantity <= 0) {
      next.remove(productId);
    } else {
      next[productId] = quantity;
    }
    emit(state.copyWith(cart: next));
  }
}
