import 'dart:math' as math;
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class HeaderTitle extends StatelessWidget {
  final String title;

  const HeaderTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    const maroon = Color(0xFF7A0C0C);
    const gold = Color(0xFFF5B301);
    const lineColor = Color(0xFFE3703E);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            height: 1.2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, lineColor],
              ),
            ),
          ),
        ),
        _Diamond(color: lineColor),
        SizedBox(width: 2.w),
        _FourPointStar(color: gold, size: 5.w),
        SizedBox(width: 2.5.w),

        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 17.sp,
            color: isDark ? primarylightColor : maroon,
          ),
        ),

        SizedBox(width: 2.5.w),
        _FourPointStar(color: gold, size: 5.w),
        SizedBox(width: 2.w),
        _Diamond(color: lineColor),
        // ---- right fading line ----
        Expanded(
          child: Container(
            height: 1.2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [lineColor, Colors.transparent],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Small rotated-square (rhombus) outline
class _Diamond extends StatelessWidget {
  final Color color;
  final double size;

  const _Diamond({required this.color, this.size = 10});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.4),
        ),
      ),
    );
  }
}

// Four-pointed sparkle/star
class _FourPointStar extends StatelessWidget {
  final Color color;
  final double size;

  const _FourPointStar({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _StarPainter(color: color),
    );
  }
}

class _StarPainter extends CustomPainter {
  final Color color;
  _StarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // four-point star: sharp N/S/E/W tips with slight inner waist
    path.moveTo(cx, 0);
    path.quadraticBezierTo(cx + w * 0.08, cy - h * 0.08, w, cy);
    path.quadraticBezierTo(cx + w * 0.08, cy + h * 0.08, cx, h);
    path.quadraticBezierTo(cx - w * 0.08, cy + h * 0.08, 0, cy);
    path.quadraticBezierTo(cx - w * 0.08, cy - h * 0.08, cx, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) =>
      oldDelegate.color != color;
}
