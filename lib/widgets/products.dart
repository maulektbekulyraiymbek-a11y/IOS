import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/evently_store.dart';
import '../screens/details.dart';

const lime = Color(0xffdeefad), ink = Color(0xff22321a);
const heading = TextStyle(
  fontSize: 28,
  fontWeight: FontWeight.w700,
  letterSpacing: -1,
);

class ProductPhoto extends StatelessWidget {
  const ProductPhoto(this.product, {super.key});
  final Product product;
  @override
  Widget build(BuildContext context) {
    if (product.isService) {
      return Image.asset('assets/${product.image}.jpg', fit: BoxFit.cover);
    }
    return ColoredBox(
      color: const Color(0xffeeefe9),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Image.network(
          product.image,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Center(
            child: Icon(Icons.photo_outlined, size: 38, color: ink),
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
      final columns = w < 315
          ? 1
          : w < 620
          ? 2
          : w < 850
          ? 3
          : 4;
      return Wrap(
        spacing: 12,
        runSpacing: 16,
        children: [
          for (final p in items)
            SizedBox(
              width: (w - 12 * (columns - 1)) / columns,
              child: ProductCard(p, key: ValueKey(p.id)),
            ),
        ],
      );
    },
  );
}

class ProductCard extends StatelessWidget {
  const ProductCard(this.product, {super.key});
  final Product product;
  @override
  Widget build(BuildContext context) {
    final p = product;
    final saved = context.select<EventlyStore, bool>((s) => s.contains(p.id));
    final palette = Theme.of(context).colorScheme;
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(19),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openDetails(context, p),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.62,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductPhoto(p),
                  Positioned(
                    right: 7,
                    top: 7,
                    child: IconButton.filled(
                      tooltip: saved
                          ? 'Убрать из подборки'
                          : 'Добавить в подборку',
                      style: IconButton.styleFrom(
                        backgroundColor: saved
                            ? lime
                            : Colors.white.withValues(alpha: .94),
                        foregroundColor: ink,
                        minimumSize: const Size.square(36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: Icon(
                        saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 21,
                      ),
                      onPressed: () =>
                          context.read<EventlyStore>().toggleSaved(p),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 12, 13, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.isService ? 'УСЛУГА' : 'ОБОРУДОВАНИЕ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: .6,
                          ),
                        ),
                      ),
                      if (p.rating != null) ...[
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Color(0xffe7a533),
                        ),
                        Text(
                          p.rating!.toStringAsFixed(1),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  LayoutBuilder(
                    builder: (context, box) => ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: box.maxWidth < 200
                            ? MediaQuery.textScalerOf(context).scale(16) * 2.4
                            : 0,
                      ),
                      child: Text(
                        p.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          letterSpacing: -.4,
                          height: 1.18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    p.isService
                        ? (MediaQuery.sizeOf(context).width < 490
                              ? p.name
                              : '${p.name} · ${p.city}')
                        : 'Техника для событий',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 11),
                  Text(
                    p.formattedPrice,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
