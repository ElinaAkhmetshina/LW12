import 'package:equatable/equatable.dart';
import '../../models/cart_item.dart';

class CartState extends Equatable {
  final List<CartItem> items;
  final double totalPrice;
  final int count;

  const CartState({
    required this.items,
    required this.totalPrice,
    required this.count,
  });

  const CartState.initial()
      : items = const [],
        totalPrice = 0,
        count = 0;

  factory CartState.fromItems(List<CartItem> items) {
    final total = items.fold<double>(0, (sum, item) => sum + item.subtotal);
    final count = items.fold<int>(0, (sum, item) => sum + item.quantity);
    return CartState(
      items: List.unmodifiable(items),
      totalPrice: total,
      count: count,
    );
  }

  @override
  List<Object?> get props => [items, totalPrice, count];
}
