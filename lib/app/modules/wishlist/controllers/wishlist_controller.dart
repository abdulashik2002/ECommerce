import 'package:ashik_ecommerce/app/data/models/product.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class WishlistController extends GetxController {
  static const String _storageKey = 'wishlist_ids';
  final GetStorage _box = GetStorage();

  final RxSet<int> favoriteIds = <int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    final List<dynamic>? stored = _box.read<List<dynamic>>(_storageKey);
    if (stored != null) {
      favoriteIds.addAll(stored.map((e) => (e as num).toInt()));
    }
  }

  bool isWishlisted(Product product) => favoriteIds.contains(product.id);

  void toggle(Product product) {
    if (favoriteIds.contains(product.id)) {
      favoriteIds.remove(product.id);
    } else {
      favoriteIds.add(product.id);
    }
    _box.write(_storageKey, favoriteIds.toList());
  }
}


