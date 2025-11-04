import 'package:ashik_ecommerce/app/data/models/product.dart';
import 'package:ashik_ecommerce/app/data/models/cart_item.dart';
import 'package:get/get.dart';

class CartController extends GetxController {
  final RxMap<int, CartItem> idToItem = <int, CartItem>{}.obs;

  void add(Product product) {
    final CartItem? existing = idToItem[product.id];
    if (existing != null) {
      existing.quantity += 1;
      // Trigger Rx update by reassigning the map entry
      idToItem[product.id] = existing;
    } else {
      idToItem[product.id] = CartItem(product: product, quantity: 1);
    }
    Get.snackbar('Added to Cart', product.title, snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 1));
  }

  void increment(int productId) {
    final CartItem? item = idToItem[productId];
    if (item == null) return;
    item.quantity += 1;
    idToItem[productId] = item;
  }

  void decrement(int productId) {
    final CartItem? item = idToItem[productId];
    if (item == null) return;
    if (item.quantity <= 1) {
      idToItem.remove(productId);
    } else {
      item.quantity -= 1;
      idToItem[productId] = item;
    }
  }

  void remove(int productId) {
    idToItem.remove(productId);
  }

  List<CartItem> get items => idToItem.values.toList(growable: false);

  int get totalItems => idToItem.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => idToItem.values.fold(0.0, (sum, item) => sum + item.lineTotal);

  void clear() {
    idToItem.clear();
  }
}


