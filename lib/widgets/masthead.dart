import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'brand.dart';

class Masthead extends StatelessWidget {
  const Masthead({required this.search, super.key});
  final Widget search;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth;
      final mobile = w < 720;
      final pad = mobile ? (w < 335 ? 14.0 : 20.0) : w * .042;
      final width = mobile ? w * .542 : w * .51;
      final art = mobile ? w * .414 : w * .43;
      final h = mobile
          ? (w * .31).clamp(102.0, 154.0)
          : (w * .261).clamp(240.0, 330.0);
      return ClipRRect(
        borderRadius: BorderRadius.circular(mobile ? 22 : 30),
        child: ColoredBox(
          color: violet,
          child: Stack(
            children: [
              Positioned(
                right: mobile ? -art * .095 : art * .017,
                top: 0,
                width: art,
                height: h,
                child: const ExcludeSemantics(
                  child: FittedBox(fit: BoxFit.contain, child: _Party()),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: pad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: mobile ? h : null,
                      width: width,
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: mobile ? 0 : h * .13,
                          bottom: mobile ? 0 : h * .107,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: const Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: 'Команда для\nвашего '),
                                      TextSpan(
                                        text: 'события',
                                        style: TextStyle(color: sun),
                                      ),
                                    ],
                                  ),
                                  style: TextStyle(
                                    fontSize: 68,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -3.6,
                                    height: 1.03,
                                    color: Colors.white,
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: -15,
                                  width: 257,
                                  height: 18,
                                  child: CustomPaint(painter: _Underline()),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: mobile ? double.infinity : w * .497,
                      child: search,
                    ),
                    SizedBox(height: mobile ? pad : h * .133),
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

class _Party extends StatelessWidget {
  const _Party();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 504,
    height: 312,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: CustomPaint(painter: _Doodles())),
        const Positioned(
          left: 55,
          top: 49,
          child: _Instant('toast', -.145, 210, 226),
        ),
        const Positioned(
          right: 56,
          top: 28,
          child: _Instant('confetti', .15, 211, 251),
        ),
        Positioned(
          left: 198,
          top: 183,
          child: Transform.rotate(
            angle: .21,
            child: const CustomPaint(
              size: Size.square(102),
              painter: _Sticker(),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Instant extends StatelessWidget {
  const _Instant(this.image, this.angle, this.width, this.height);
  final String image;
  final double angle, width, height;
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: angle,
    child: Container(
      width: width,
      height: height,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 23),
      decoration: BoxDecoration(
        color: const Color(0xfffffdf7),
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40140555),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Image.asset('assets/$image.jpg', fit: BoxFit.cover),
    ),
  );
}

class _Sticker extends CustomPainter {
  const _Sticker();
  @override
  void paint(Canvas c, Size s) {
    final path = Path();
    for (int i = 0; i < 36; i++) {
      final r = i.isEven ? 51 : 43;
      final x = 51 + r * math.cos(i * math.pi / 18),
          y = 51 + r * math.sin(i * math.pi / 18);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    c.drawPath(path, Paint()..color = sun);
    final p = Paint()..color = ink;
    for (double x in [41.0, 61.0]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, 40), width: 7, height: 17),
        p,
      );
    }
    c.drawPath(
      Path()
        ..moveTo(29, 56)
        ..cubicTo(36, 80, 67, 80, 73, 56),
      p
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4.5,
    );
  }

  @override
  bool shouldRepaint(_Sticker oldDelegate) => false;
}

class _Underline extends CustomPainter {
  const _Underline();
  @override
  void paint(Canvas c, Size s) => c.drawPath(
    Path()
      ..moveTo(0, 14)
      ..quadraticBezierTo(100, -6, 255, 6)
      ..quadraticBezierTo(111, 5, 4, 18)
      ..close(),
    Paint()..color = sun,
  );
  @override
  bool shouldRepaint(_Underline oldDelegate) => false;
}

class _Doodles extends CustomPainter {
  const _Doodles();
  @override
  void paint(Canvas c, Size s) {
    void spark(double x, double y, double r, Color color) {
      c.save();
      c.translate(x, y);
      final p = Path()..moveTo(0, -r);
      for (int i = 0; i < 4; i++) {
        c.drawPath(
          p
            ..quadraticBezierTo(r * .06, -r * .05, r, 0)
            ..lineTo(0, 0)
            ..close(),
          Paint()..color = color,
        );
        c.rotate(math.pi / 2);
        p.reset();
        p.moveTo(0, -r);
      }
      c.restore();
    }

    spark(31, 56, 25, sun);
    spark(5, 85, 10, Colors.white);
    spark(464, 236, 21, sun);
    spark(486, 205, 10, Colors.white);
    final pen = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c.drawPath(
      Path()
        ..moveTo(442, 25)
        ..lineTo(456, 4)
        ..moveTo(453, 35)
        ..lineTo(481, 23)
        ..moveTo(457, 49)
        ..lineTo(483, 48),
      pen,
    );
    c.drawPath(
      Path()
        ..moveTo(-57, 216)
        ..cubicTo(-11, 261, 51, 194, 18, 181)
        ..cubicTo(-12, 171, -7, 254, 70, 225),
      pen,
    );
  }

  @override
  bool shouldRepaint(_Doodles oldDelegate) => false;
}
