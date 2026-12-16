import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const ink = Color(0xff171627);
const violet = Color(0xff5637ee);
const sun = Color(0xffffe05a);
const heading = TextStyle(
  fontSize: 30,
  fontWeight: FontWeight.w700,
  letterSpacing: -1.15,
  height: 1.12,
);
const subhead = TextStyle(
  fontSize: 19,
  fontWeight: FontWeight.w600,
  letterSpacing: -.5,
);
const frameWidth = 1280.0;
double gutter(double width) => width < 600
    ? 16
    : width < 900
    ? 24
    : 40;

ThemeData eventTheme(bool dark) {
  final bg = dark ? const Color(0xff14131d) : Colors.white;
  final colors =
      ColorScheme.fromSeed(
        seedColor: violet,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: dark ? const Color(0xffb3a5ff) : violet,
        onSurface: dark ? const Color(0xfff4f2fe) : ink,
        onSurfaceVariant: dark
            ? const Color(0xffbcbaca)
            : const Color(0xff666577),
        surface: bg,
        outlineVariant: dark
            ? const Color(0xff413e50)
            : const Color(0xffe6e5ed),
        surfaceContainerLow: dark
            ? const Color(0xff211f2e)
            : const Color(0xfff5f5fa),
      );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: colors.outlineVariant),
  );
  return ThemeData(
    fontFamily: 'Golos',
    colorScheme: colors,
    scaffoldBackgroundColor: bg,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Golos',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: colors.primary, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: violet,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(
          fontFamily: 'Golos',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.onSurface,
        side: BorderSide(color: colors.outlineVariant),
        minimumSize: const Size(44, 44),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key});
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size.square(35),
          painter: _Bloom(Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(width: 7),
        const Text(
          'evently',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 31,
            letterSpacing: -1.8,
            height: 1.12,
          ),
        ),
      ],
    ),
  );
}

class _Bloom extends CustomPainter {
  const _Bloom(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    canvas.translate(r, r);
    canvas.rotate(.15);
    final p = Paint()
      ..color = color
      ..strokeWidth = r * .31
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      canvas.drawLine(Offset(0, -r * .48), Offset(0, -r * .84), p);
      canvas.rotate(math.pi / 5);
    }
    canvas.drawCircle(
      Offset.zero,
      r * .205,
      p..color = const Color(0xffffc229),
    );
  }

  @override
  bool shouldRepaint(_Bloom oldDelegate) => color != oldDelegate.color;
}

class CenterColumn extends StatelessWidget {
  const CenterColumn({required this.child, this.width = 700, super.key});
  final Widget child;
  final double width;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}
