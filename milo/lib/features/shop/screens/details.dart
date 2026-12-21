part of 'shop_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ShopProduct product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final shopCubit = context.read<ShopCubit>();
    final isWishlisted = context.select(
      (ShopCubit cubit) => cubit.state.isWishlisted(product.id),
    );
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        // title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
            onPressed: () => shopCubit.toggleWishlist(product.id),
            icon: Icon(
              Icons.favorite,
              color: isWishlisted
                  ? colorScheme.error
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SizedBox(
            height: 240,
            child: Card(
              clipBehavior: Clip.antiAlias,
              color: colorScheme.surfaceContainerLow,
              child: _ProductImage(
                url: product.image,
                fit: BoxFit.contain,
                padding: const EdgeInsets.all(20),
                iconSize: 56,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            product.category,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(product.name, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            product.weight,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '₹${product.price}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 16),
              Icon(LucideIcons.star, size: 18, color: colorScheme.primary),
              const SizedBox(width: 4),
              Text('${product.rating.toStringAsFixed(1)} (${product.reviews})'),
            ],
          ),
          const SizedBox(height: 24),
          Text('About this product', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text('Quantity', style: theme.textTheme.titleMedium),
              ),
              IconButton(
                tooltip: 'Decrease quantity',
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
                icon: const Icon(LucideIcons.minus),
              ),
              Text('$_quantity', style: theme.textTheme.titleMedium),
              IconButton(
                tooltip: 'Increase quantity',
                onPressed: () => setState(() => _quantity++),
                icon: const Icon(LucideIcons.plus),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: () {
              shopCubit.addToCart(product.id, _quantity);
              context.pop();
            },
            icon: const Icon(LucideIcons.shoppingBag),
            label: Text('Add to bag · ₹${product.price * _quantity}'),
          ),
        ),
      ),
    );
  }
}
