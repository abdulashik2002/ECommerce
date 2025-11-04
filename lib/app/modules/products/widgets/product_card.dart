import 'package:ashik_ecommerce/app/data/models/product.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: CachedNetworkImage(
                imageUrl: product.image,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                errorWidget: (context, url, error) => const Center(child: Icon(Icons.broken_image)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: _RatingBar(rate: product.rating?.rate ?? 0.0, count: product.rating?.count ?? 0),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Text(
                '₹${product.price.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingBar extends StatelessWidget {
  final double rate;
  final int count;

  const _RatingBar({required this.rate, required this.count});

  @override
  Widget build(BuildContext context) {
    final double clamped = rate.clamp(0.0, 5.0);
    final int full = clamped.floor();
    final bool half = (clamped - full) >= 0.5 && full < 5;
    final int empty = 5 - full - (half ? 1 : 0);

    final List<Widget> stars = <Widget>[
      for (int i = 0; i < full; i++) const Icon(Icons.star, size: 16, color: Colors.amber),
      if (half) const Icon(Icons.star_half, size: 16, color: Colors.amber),
      for (int i = 0; i < empty; i++) const Icon(Icons.star_border, size: 16, color: Colors.amber),
      const SizedBox(width: 4),
      Text('(${count.toString()})', style: Theme.of(context).textTheme.bodySmall),
    ];

    return Row(children: stars);
  }
}


