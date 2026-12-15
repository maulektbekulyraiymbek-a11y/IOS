import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import 'products.dart';

class Gallery extends StatefulWidget {
  const Gallery(this.product, {super.key});
  final Product product;
  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  final controller = PageController();
  int page = 0;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    if (!p.isService || p.contact.isNotEmpty) return ProductPhoto(p);
    final more = switch (p.image) {
      'present' => ['speech', 'host'],
      'photo' => ['lens', 'welcome'],
      'dj' => ['show', 'party'],
      'host' => ['welcome', 'stage'],
      'video' => ['stage', 'speech'],
      'social' => ['party', 'show'],
      'model' => ['welcome', 'party'],
      _ => ['host', 'speech'],
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView(
          controller: controller,
          onPageChanged: (i) => setState(() => page = i),
          children: [
            ProductPhoto(p),
            for (final photo in more)
              Image.asset('assets/$photo.jpg', fit: BoxFit.cover),
          ],
        ),
        for (final step in [-1, 1])
          Align(
            alignment: Alignment(step * .96, 0),
            child: IconButton.filled(
              tooltip: step == 1 ? 'Следующее фото' : 'Предыдущее фото',
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
              ),
              onPressed: () => controller.animateToPage(
                (page + step) % 3,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              ),
              icon: Icon(step == 1 ? Icons.chevron_right : Icons.chevron_left),
            ),
          ),
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < 3; i++)
                Container(
                  margin: const EdgeInsets.all(3),
                  width: i == page ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == page ? lime : Colors.white70,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
