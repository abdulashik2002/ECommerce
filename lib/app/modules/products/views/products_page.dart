import 'package:ashik_ecommerce/app/modules/products/controllers/product_controller.dart';
import 'package:ashik_ecommerce/app/modules/products/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ashik_ecommerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:go_router/go_router.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:ashik_ecommerce/app/modules/wishlist/controllers/wishlist_controller.dart';
import 'package:ashik_ecommerce/app/modules/theme/controllers/theme_controller.dart';
import 'package:google_fonts/google_fonts.dart';

class ProductsPage extends GetView<ProductController> {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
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
            final WishlistController wl = Get.find<WishlistController>();
            final int count = wl.favoriteIds.length;
            return IconButton(
              onPressed: () => context.push('/wishlist'),
              icon: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  const Icon(Icons.favorite_border),
                  if (count > 0)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Center(
                          child: Text(
                            count.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              tooltip: 'Wishlist',
            );
          }),
          Obx(() {
            final CartController cart = Get.find<CartController>();
            // Touch the RxMap values so Obx tracks changes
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
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Center(
                          child: Text(
                            count.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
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
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _FiltersBar(controller: controller),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.visibleProducts.isEmpty) {
                  return const Center(child: Text('No products found'));
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    await controller.loadInitialData();
                  },
                  child: GridView.builder(
                    controller: controller.scrollController,
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemCount: controller.visibleProducts.length + 1,
                    itemBuilder: (context, index) {
                      if (index == controller.visibleProducts.length) {
                        return Obx(
                          () => controller.isLoadingMore.value
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        );
                      }
                      final product = controller.visibleProducts[index];
                      return ProductCard(
                        product: product,
                        onTap: () => context.push('/details', extra: product),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _FiltersBar extends StatelessWidget {
  final ProductController controller;
  const _FiltersBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Column(
        children: <Widget>[
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search products',
              border: OutlineInputBorder(),
            ),
            onChanged: controller.onChangeSearch,
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Obx(() {
                  return InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton2<String>(
                        isExpanded: true,
                        value: controller.selectedCategory.value,
                        items: controller.categories
                            .map(
                              (c) => DropdownMenuItem<String>(
                                value: c,
                                child: Text(
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                  ),
                                  _capitalize(c),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val)  {
                          if (val != null) {
                            controller.onSelectCategory(val);
                          }
                        },
                        buttonStyleData: const ButtonStyleData(
                          padding: EdgeInsets.zero,
                          height: 30,
                        ),
                        iconStyleData: const IconStyleData(
                          icon: Icon(Icons.keyboard_arrow_down_rounded),
                        ),
                        dropdownStyleData: DropdownStyleData(
                          width:
                              MediaQuery.of(context).size.width *
                              0.44, // auto match parent Expanded width
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(8),
                              bottomRight: Radius.circular(8),
                            ),
                            color: Colors.white,
                            boxShadow: const [
                              BoxShadow(
                                color: Color.fromARGB(255, 181, 182, 182),
                                offset: Offset(0, 3),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                           offset: const Offset(-12, -12),
                          scrollbarTheme: ScrollbarThemeData(
                            radius: const Radius.circular(10),
                            thickness: WidgetStateProperty.all<double>(5),
                          ),
                          maxHeight: 320,
                          padding: const EdgeInsets.all(10),
                          elevation: 2,
                        ),
                        menuItemStyleData: const MenuItemStyleData(height: 50),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Obx(() {
                  return InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Sort',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton2<SortOrder>(
                        isExpanded: true,
                        value: controller.sortOrder.value,
                        items:  [
                          DropdownMenuItem(
                            value: SortOrder.none,
                            child: Text(
                              'Sort: Default',
                              style: GoogleFonts.inter(
                                    fontSize: 14,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: SortOrder.lowToHigh,
                            child: Text(
                              style: GoogleFonts.inter(
                                    fontSize: 14,
                                  ),
                              'Price: Low to High',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: SortOrder.highToLow,
                            child: Text(
                              style: GoogleFonts.inter(
                                    fontSize: 14,
                                  ),
                              'Price: High to Low',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.onChangeSort(val);
                        },
                        buttonStyleData: const ButtonStyleData(
                          padding: EdgeInsets.zero,
                          height: 30,
                        ),
                        iconStyleData: const IconStyleData(
                          icon: Icon(Icons.keyboard_arrow_down_rounded),
                        ),
                        dropdownStyleData: DropdownStyleData(
                          width:
                              MediaQuery.of(context).size.width *
                              0.44, // auto match parent Expanded width
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(8),
                              bottomRight: Radius.circular(8),
                            ),
                            color: Colors.white,
                            boxShadow: const [
                              BoxShadow(
                                color: Color.fromARGB(255, 181, 182, 182),
                                offset: Offset(0, 3),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          offset: const Offset(-12, -12),
                          scrollbarTheme: ScrollbarThemeData(
                            radius: const Radius.circular(10),
                            thickness: WidgetStateProperty.all<double>(5),
                          ),
                          maxHeight: 320,
                          padding: const EdgeInsets.all(10),
                          elevation: 2,
                        ),
                        menuItemStyleData: const MenuItemStyleData(height: 50),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _capitalize(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1);
}
