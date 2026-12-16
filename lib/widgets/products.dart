import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/evently_store.dart';
import '../screens/details.dart';
import 'brand.dart';

class ProductPhoto extends StatelessWidget {
  const ProductPhoto(this.product, {super.key});
  final Product product;
  @override
  Widget build(BuildContext context) {
    if (product.isService) {
      final focus = switch (product.portrait) {
        'mc' => -.57,
        'guest' => -.7,
        'fashion' => -.55,
        'coordinator' => -.4,
        'phone' => -.45,
        'weddingman' => -.65,
        _ => -.12,
      };
      return Image.asset(
        'assets/${product.portrait}.jpg',
        fit: BoxFit.cover,
        alignment: Alignment(0, focus),
        errorBuilder: (_, _, _) => const ColoredBox(
          color: violet,
          child: Center(child: Icon(Icons.person, color: Colors.white)),
        ),
      );
    }
    return ColoredBox(
      color: const Color(0xfff5f4f9),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Image.network(
          product.image,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Center(
            child: Icon(Icons.camera_alt_outlined, size: 38, color: ink),
          ),
        ),
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  const ProductGrid(this.items, {super.key});
  final List<Product> items;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth;
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final effective = w / scale.clamp(1, 1.6);
      final columns = effective < 310
          ? 1
          : effective < 670
          ? 2
          : effective < 966
          ? 3
          : 4;
      final spacing = w < 600 ? 12.0 : 22.0;
      return Wrap(
        spacing: spacing,
        runSpacing: w < 600 ? 24 : 34,
        children: [
          for (final p in items)
            SizedBox(
              width: (w - spacing * (columns - 1)) / columns,
              child: ProductCard(p, key: ValueKey(p.id)),
            ),
        ],
      );
    },
  );
}

class ProductCard extends StatefulWidget {
  const ProductCard(this.product, {super.key});
  final Product product;
  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final saved = context.select<EventlyStore, bool>((s) => s.contains(p.id));
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, c) {
        final small = c.maxWidth < 230;
        final label = TextStyle(
          fontSize: small ? 12 : 14,
          color: colors.onSurfaceVariant,
        );
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => openDetails(context, p),
            borderRadius: BorderRadius.circular(18),
            onHover: (value) => setState(() => hover = value),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(small ? 15 : 20),
                  child: AspectRatio(
                    aspectRatio: small ? 1.04 : 1.35,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(
                          color: colors.surfaceContainerLow,
                          child: AnimatedScale(
                            scale: hover ? 1.045 : 1,
                            duration: const Duration(milliseconds: 230),
                            child: ProductPhoto(p),
                          ),
                        ),
                        if (p.rating != null)
                          Positioned(
                            left: small ? 8 : 13,
                            top: small ? 9 : 14,
                            child: Rating(p.rating!),
                          ),
                        Positioned(
                          right: small ? 6 : 10,
                          top: small ? 6 : 10,
                          child: IconButton.filled(
                            tooltip: saved
                                ? 'Убрать из подборки'
                                : 'Добавить в подборку',
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: saved ? violet : ink,
                              minimumSize: Size.square(small ? 33 : 39),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: () =>
                                context.read<EventlyStore>().toggleSaved(p),
                            icon: Icon(
                              saved
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: small ? 19 : 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(1, small ? 9 : 13, 1, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.isService ? p.name : p.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: small ? 16 : 20,
                          letterSpacing: -.6,
                          fontWeight: FontWeight.w700,
                          color: hover ? colors.primary : colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        p.isService ? p.title : 'Оборудование',
                        style: label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (p.isService) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: small ? 13 : 16,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                p.city,
                                style: label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!small) Text(p.experience, style: label),
                          ],
                        ),
                      ],
                      const SizedBox(height: 7),
                      Text(
                        '${p.isService ? "от " : ""}${p.formattedPrice}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: small ? 15 : 17,
                          letterSpacing: -.35,
                        ),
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
  }
}

class Rating extends StatelessWidget {
  const Rating(this.value, {super.key});
  final double value;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(7, 5, 9, 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 17, color: Color(0xffffaf00)),
          const SizedBox(width: 2),
          Text(
            value.toStringAsFixed(1),
            style: const TextStyle(
              color: ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}
