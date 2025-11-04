import 'package:ashik_ecommerce/app/data/models/product.dart';
import 'package:ashik_ecommerce/app/modules/cart/views/cart_page.dart';
import 'package:ashik_ecommerce/app/modules/products/views/product_details_page.dart';
import 'package:ashik_ecommerce/app/modules/products/views/products_page.dart';
import 'package:ashik_ecommerce/app/modules/wishlist/views/wishlist_page.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (context, state) => const ProductsPage(),
    ),
    GoRoute(
      path: '/details',
      builder: (context, state) {
        final Product product = state.extra as Product;
        return ProductDetailsPage(product: product);
      },
    ),
    GoRoute(
      path: '/cart',
      builder: (context, state) => const CartPage(),
    ),
    GoRoute(
      path: '/wishlist',
      builder: (context, state) => const WishlistPage(),
    ),
  ],
);


