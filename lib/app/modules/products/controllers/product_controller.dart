import 'package:ashik_ecommerce/app/data/models/product.dart';
import 'package:ashik_ecommerce/app/data/repositories/product_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum SortOrder { none, lowToHigh, highToLow }

class ProductController extends GetxController {
  final ProductRepository repository;

  ProductController({required this.repository});

  final ScrollController scrollController = ScrollController();

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;

  final RxList<String> categories = <String>[].obs;
  final RxString selectedCategory = 'All'.obs;

  final RxString searchQuery = ''.obs;
  final Rx<SortOrder> sortOrder = SortOrder.none.obs;

  final int pageSize = 10;
  int _visibleCount = 0;

  // Full dataset for current category
  List<Product> _categoryDataset = <Product>[];
  // Filtered+sorted dataset according to search and sort
  List<Product> _workingSet = <Product>[];
  final RxList<Product> visibleProducts = <Product>[].obs;

  @override
  void onInit() {
    super.onInit();
    _setupScrollListener();
    _setupSearchDebounce();
    loadInitialData();
  }

  void _setupSearchDebounce() {
    debounce<String>(searchQuery, (_) {
      _applyFiltersAndSorting();
      _resetPagination();
    }, time: const Duration(milliseconds: 300));
  }

  void _setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
        loadMore();
      }
    });
  }

  Future<void> loadInitialData() async {
    isLoading.value = true;
    try {
      final fetchedCategories = await repository.fetchCategories();
      categories.assignAll(['All', ...fetchedCategories]);
      await _loadCategory('All');
    } catch (e, s) {
      debugPrint('fetchCategories failed: $e');
      debugPrint('$s');
      // Fallback: even if categories API fails, try loading all products
      categories.assignAll(['All']);
      try {
        _categoryDataset = await repository.fetchAllProducts();
        _applyFiltersAndSorting();
        _resetPagination();
      } catch (e2, s2) {
        debugPrint('fetchAllProducts fallback failed: $e2');
        debugPrint('$s2');
        _categoryDataset = <Product>[];
        _workingSet = <Product>[];
        visibleProducts.clear();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onSelectCategory(String category) async {
    if (selectedCategory.value == category) return;
    selectedCategory.value = category;
    await _loadCategory(category);
  }

  Future<void> _loadCategory(String category) async {
    isLoading.value = true;
    try {
      if (category == 'All') {
        _categoryDataset = await repository.fetchAllProducts();
      } else {
        _categoryDataset = await repository.fetchByCategory(category);
      }
      _applyFiltersAndSorting();
      _resetPagination();
    } catch (e, s) {
      debugPrint('loadCategory("$category") failed: $e');
      debugPrint('$s');
      _categoryDataset = <Product>[];
      _workingSet = <Product>[];
      visibleProducts.clear();
    } finally {
      isLoading.value = false;
    }
  }

  void onChangeSort(SortOrder order) {
    sortOrder.value = order;
    _applyFiltersAndSorting();
    _resetPagination();
  }

  void onChangeSearch(String text) {
    searchQuery.value = text;
  }

  void _applyFiltersAndSorting() {
    final String q = searchQuery.value.trim().toLowerCase();
    List<Product> results = _categoryDataset;
    if (q.isNotEmpty) {
      results = results
          .where((p) => p.title.toLowerCase().contains(q))
          .toList(growable: false);
    }

    switch (sortOrder.value) {
      case SortOrder.lowToHigh:
        results.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOrder.highToLow:
        results.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOrder.none:
        // leave order as provided by API
        break;
    }
    _workingSet = results;
  }

  void _resetPagination() {
    _visibleCount = 0;
    visibleProducts.clear();
    loadMore();
  }

  void loadMore() {
    if (isLoadingMore.value) return;
    if (_visibleCount >= _workingSet.length) return;
    isLoadingMore.value = true;
    final int next = (_visibleCount + pageSize).clamp(0, _workingSet.length);
    visibleProducts.addAll(_workingSet.getRange(_visibleCount, next));
    _visibleCount = next;
    isLoadingMore.value = false;
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}


