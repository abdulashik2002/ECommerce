import 'package:ashik_ecommerce/app/data/providers/api_client.dart';
import 'package:ashik_ecommerce/app/data/repositories/product_repository.dart';
import 'package:ashik_ecommerce/app/modules/products/controllers/product_controller.dart';
import 'package:ashik_ecommerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:ashik_ecommerce/app/modules/wishlist/controllers/wishlist_controller.dart';
import 'package:get/get.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiClient>(() => ApiClient(), fenix: true);
    Get.lazyPut<ProductRepository>(() => ProductRepository(apiClient: Get.find<ApiClient>()), fenix: true);
    Get.put<ProductController>(ProductController(repository: Get.find<ProductRepository>()), permanent: true);
    Get.put<CartController>(CartController(), permanent: true);
    Get.put<WishlistController>(WishlistController(), permanent: true);
  }
}


