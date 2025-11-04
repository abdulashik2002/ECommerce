<div align="center">

# E-Commerce App (Flutter)

Product listing with filtering, sorting, infinite scroll; wishlist, cart, product details; GetX state; Dio networking; image caching; dark mode; go_router navigation; Hive caching; optional Firebase auth (basic init only).

</div>

---

## Features
- Product list (grid, 2 cols) with search, categories, price sort, infinite scroll
- Product details: image, title, price, description, add to cart, wishlist toggle
- Wishlist page: selection to add multiple to cart, remove, go_router navigation
- Cart page: quantity +/-, remove, total, green checkout toast that clears cart and routes home
- Dark mode toggle (AppBar) on Products, Wishlist, Cart
- Caching: Hive (TTL 60m) for products/categories
- Networking: Dio + LogInterceptor; images via CachedNetworkImage

## Tech Stack
- Flutter, Dart
- GetX (state), go_router (navigation)
- Dio, CachedNetworkImage
- Hive, GetStorage
- Firebase Core/Auth (init only, optional)

## Structure
```
lib/
  app/
    bindings/
    data/{cache,models,providers,repositories}
    modules/{products,product_details,cart,wishlist,theme,auth}
    routes/
  main.dart
```

## Setup
```bash
flutter pub get
flutter run
```

## API
- Base: https://fakestoreapi.com
- Endpoints: /products, /products/categories, /products/category/{name}
