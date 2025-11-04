import 'package:ashik_ecommerce/app/data/models/product.dart';
import 'package:ashik_ecommerce/app/data/repositories/product_repository.dart';
import 'package:ashik_ecommerce/app/modules/products/widgets/product_card.dart';
import 'package:ashik_ecommerce/app/modules/wishlist/controllers/wishlist_controller.dart';
import 'package:ashik_ecommerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ashik_ecommerce/app/modules/theme/controllers/theme_controller.dart';
import 'package:go_router/go_router.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  late final ProductRepository _repository;
  late final Future<List<Product>> _allProductsFuture;
  final Set<int> _selectedIds = <int>{};

  @override
  void initState() {
    super.initState();
    _repository = Get.find<ProductRepository>();
    _allProductsFuture = _repository.fetchAllProducts();
  }

  @override
  Widget build(BuildContext context) {
    final WishlistController wishlist = Get.find<WishlistController>();
    final CartController cart = Get.find<CartController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist'),
        centerTitle: true,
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
          Obx(() {
            final CartController cart = Get.find<CartController>();
            final int count = cart.idToItem.values.fold(0, (s, i) => s + i.quantity);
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
        ],
      ),
      body: Obx(() {
        if (wishlist.favoriteIds.isEmpty) {
          return const _EmptyWishlist();
        }
        return FutureBuilder<List<Product>>(
          future: _allProductsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('Failed to load wishlist'));
            }
            final List<Product> all = snapshot.data ?? <Product>[];
            final Set<int> ids = wishlist.favoriteIds;
            final List<Product> liked = all.where((p) => ids.contains(p.id)).toList(growable: false);
            if (liked.isEmpty) {
              return const _EmptyWishlist();
            }
            return GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: liked.length,
              itemBuilder: (context, index) {
                final product = liked[index];
                final bool isSelected = _selectedIds.contains(product.id);
                return Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: ProductCard(
                        product: product,
                        onTap: () => context.push('/details', extra: product),
                      ),
                    ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Row(
                        children: <Widget>[
                          Material(
                            color: Colors.transparent,
                            child: InkResponse(
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    _selectedIds.remove(product.id);
                                  } else {
                                    _selectedIds.add(product.id);
                                  }
                                });
                              },
                              radius: 20,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected ? Theme.of(context).colorScheme.primary : Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    // ignore: deprecated_member_use
                                    BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 6, offset: const Offset(0, 2)),
                                  ],
                                ),
                                padding: const EdgeInsets.all(6),
                                child: Icon(
                                  isSelected ? Icons.check : Icons.add_shopping_cart_outlined,
                                  size: 18,
                                  color: isSelected ? Colors.white : Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Material(
                            color: Colors.transparent,
                            child: InkResponse(
                              onTap: () {
                                // remove from wishlist
                                wishlist.toggle(product);
                                // also remove selection if present
                                setState(() {
                                  _selectedIds.remove(product.id);
                                });
                              },
                              radius: 20,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    // ignore: deprecated_member_use
                                    BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 6, offset: const Offset(0, 2)),
                                  ],
                                ),
                                padding: const EdgeInsets.all(6),
                                child: const Icon(
                                  Icons.favorite,
                                  size: 18,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      }),
      bottomNavigationBar: SafeArea(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: _selectedIds.isEmpty ? 0 : null,
          child: _selectedIds.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${_selectedIds.length} selected',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            // We already have all products loaded in _allProductsFuture
                            final List<Product> all = await _allProductsFuture;
                            final Map<int, Product> idToProduct = {for (final p in all) p.id: p};
                            for (final int id in _selectedIds) {
                              final Product? p = idToProduct[id];
                              if (p != null) {
                                cart.add(p);
                              }
                            }
                            setState(() {
                              _selectedIds.clear();
                            });
                            // ignore: use_build_context_synchronously
                            if (mounted) context.push('/cart');
                          },
                          child: const Text('Checkout selected'),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _EmptyWishlist extends StatelessWidget {
  const _EmptyWishlist();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const <Widget>[
          Icon(Icons.favorite_border, size: 72, color: Colors.grey),
          SizedBox(height: 12),
          Text('Your wishlist is empty'),
        ],
      ),
    );
  }
}


// old selection-based UI restored above

