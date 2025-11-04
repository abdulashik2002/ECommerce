import 'package:ashik_ecommerce/app/data/models/product.dart';
import 'package:ashik_ecommerce/app/data/providers/api_client.dart';
import 'package:ashik_ecommerce/app/data/cache/cache_service.dart';

class ProductRepository {
  final ApiClient apiClient;
  final CacheService _cache = CacheService();

  ProductRepository({required this.apiClient});

  Future<List<Product>> fetchAllProducts() async {
    const String cacheKey = 'products_all';
    final List<dynamic>? cached = await _cache.getList(cacheKey);
    if (cached != null) {
      return cached
          .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final response = await apiClient.get('/products');
    final List<dynamic> data = response.data as List<dynamic>;
    await _cache.setList(cacheKey, data);
    return data
        .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<String>> fetchCategories() async {
    const String cacheKey = 'categories_all';
    final List<dynamic>? cached = await _cache.getList(cacheKey);
    if (cached != null) {
      return cached.map((e) => e.toString()).toList();
    }
    final response = await apiClient.get('/products/categories');
    final List<dynamic> data = response.data as List<dynamic>;
    await _cache.setList(cacheKey, data);
    return data.map((e) => e.toString()).toList();
  }

  Future<List<Product>> fetchByCategory(String category) async {
    final String cacheKey = 'products_category_$category';
    final List<dynamic>? cached = await _cache.getList(cacheKey);
    if (cached != null) {
      return cached
          .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final response = await apiClient.get('/products/category/$category');
    final List<dynamic> data = response.data as List<dynamic>;
    await _cache.setList(cacheKey, data);
    return data
        .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}


