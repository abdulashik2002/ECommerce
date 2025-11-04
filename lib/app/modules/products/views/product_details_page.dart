import 'package:ashik_ecommerce/app/data/models/product.dart';
import 'package:ashik_ecommerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:ashik_ecommerce/app/modules/wishlist/controllers/wishlist_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

class ProductDetailsPage extends StatelessWidget {
  final Product product;
  const ProductDetailsPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final WishlistController wishlist = Get.find<WishlistController>();
    final CartController cart = Get.find<CartController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: <Widget>[
          Obx(() {
            final CartController cart = Get.find<CartController>();
            final int count = cart.idToItem.values.fold(0, (sum, item) => sum + item.quantity);
            return IconButton(
              onPressed: () => context.push('/cart'),
              icon: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  const Icon(Icons.shopping_cart_outlined),
                  if (count > 0)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                        child: Center(
                          child: Text(
                            count.toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              tooltip: 'Cart',
            );
          }),
          Obx(() {
            // Touch the Rx set directly so Obx tracks it
            final bool isFav = wishlist.favoriteIds.contains(product.id);
            return IconButton(
              icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
              onPressed: () => wishlist.toggle(product),
            );
          }),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AspectRatio(
                aspectRatio: 1,
                child: CachedNetworkImage(
                  imageUrl: product.image,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Center(child: Icon(Icons.broken_image)),
                ),
              ),
              const SizedBox(height: 16),
              Text(product.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('₹${product.price.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              Text(product.description, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: <Widget>[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => cart.add(product),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Add to Cart'),
                  style: Theme.of(context).elevatedButtonTheme.style,
                ),
              ),
              const SizedBox(width: 12),
              Obx(() {
                // Directly reference Rx to ensure proper tracking
                final bool isFav = wishlist.favoriteIds.contains(product.id);
                return OutlinedButton.icon(
                  onPressed: () => wishlist.toggle(product),
                  icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
                  label: Text(isFav ? 'Wishlisted' : 'Wishlist'),
                  style: Theme.of(context).outlinedButtonTheme.style,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}


