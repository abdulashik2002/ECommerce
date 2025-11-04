// ignore_for_file: deprecated_member_use

import 'package:ashik_ecommerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ashik_ecommerce/app/modules/theme/controllers/theme_controller.dart';
import 'package:go_router/go_router.dart';

class CartPage extends GetView<CartController> {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: <Widget>[
          Obx(() {
            final ThemeController tc = Get.find<ThemeController>();
            final bool isDark = tc.themeMode.value == ThemeMode.dark;
            return IconButton(
              onPressed: tc.toggleTheme,
              icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
              tooltip: 'Toggle theme',
            );
          }),
        ],
      ),
      body: Obx(() {
        final items = controller.items;
        if (items.isEmpty) {
          return const _EmptyCart();
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CachedNetworkImage(
                        imageUrl: item.product.image,
                        fit: BoxFit.cover,
                        placeholder: (c, u) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        errorWidget: (c, u, e) => const Icon(Icons.broken_image),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(item.product.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyLarge),
                          const SizedBox(height: 6),
                          Text('₹${item.product.price.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 12),
                          Row(
                            children: <Widget>[
                              IconButton(
                                onPressed: () => controller.decrement(item.product.id),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text(item.quantity.toString(), style: Theme.of(context).textTheme.titleMedium),
                              IconButton(
                                onPressed: () => controller.increment(item.product.id),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: () => controller.remove(item.product.id),
                                icon: const Icon(Icons.delete_outline),
                                color: Colors.redAccent,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
      bottomNavigationBar: Obx(() {
        final items = controller.items;
        if (items.isEmpty) return const SizedBox.shrink();
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -2)),
              ],
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text('Total', style: Theme.of(context).textTheme.bodyMedium),
                      Text('₹${controller.totalPrice.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.snackbar(
                        'Success',
                        'Order was Confirmed Proceed to Payment',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.green,
                        colorText: Colors.white,
                      );
                      controller.clear();
                      Future.delayed(const Duration(milliseconds: 300), () {
                        if (context.mounted) context.go('/');
                      });
                    },
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: const Text('Checkout'),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const <Widget>[
          Icon(Icons.shopping_cart_outlined, size: 72, color: Colors.grey),
          SizedBox(height: 12),
          Text('Your cart is empty'),
        ],
      ),
    );
  }
}


