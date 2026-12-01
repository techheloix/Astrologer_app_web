// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/views/multiDesignLayout/home_widget/title_header_widgets.dart';
import 'package:astrodev_guru_customer/widget/CanvasStyle/topWaveCliper.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

const Color maroon = Colors.black12;

class BottomInfoCard extends StatelessWidget {
  const BottomInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipPath(
      clipper: WaveClipper(top: true, bottom: false),
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? darkCardColor.withValues(alpha: 0.8)
              : lightGrey.withValues(alpha: 0.5),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 70),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  children: [
                    HeaderTitle(title: 'AstroDev Guru'),
                    const SizedBox(height: 5),
                    Text(
                      'A Trusted Astrology Platform',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w400,
                        color: isDark
                            ? whiteColor.withOpacity(0.8)
                            : Colors.black.withOpacity(0.6),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Icons row ───────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildInfoItem(
                    isDark: isDark,
                    icon: _LockIcon(isDark: isDark),
                    title: 'Private &\nConfidential',
                  ),
                  _buildInfoItem(
                    isDark: isDark,
                    icon: _StarIcon(isDark: isDark),
                    title: 'Verified\nAstrologers',
                  ),
                  _buildInfoItem(
                    isDark: isDark,
                    icon: _CardIcon(isDark: isDark),
                    title: 'Secure\nPayments',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required bool isDark,
    required Widget icon,
    required String title,
  }) {
    final itemColor = isDark ? primarylightColor : maroon;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 64,
          width: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: itemColor.withOpacity(0.7), width: 1),
            color: itemColor.withValues(alpha: 0.1),
          ),
          child: Center(child: icon),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: itemColor.withValues(alpha: 0.7),
            letterSpacing: 0.4,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _LockIcon extends StatelessWidget {
  final bool isDark;
  const _LockIcon({required this.isDark});
  @override
  Widget build(BuildContext context) => CustomPaint(
        size: const Size(26, 26),
        painter: _LockPainter(isDark: isDark),
      );
}

class _LockPainter extends CustomPainter {
  final bool isDark;
  _LockPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final itemColor = isDark ? primarylightColor : maroon;
    final paint = Paint()
      ..color = itemColor.withValues(alpha: 0.7)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    final shacklePath = Path()
      ..moveTo(w * 0.3, h * 0.45)
      ..lineTo(w * 0.3, h * 0.3)
      ..quadraticBezierTo(w * 0.3, h * 0.1, w * 0.5, h * 0.1)
      ..quadraticBezierTo(w * 0.7, h * 0.1, w * 0.7, h * 0.3)
      ..lineTo(w * 0.7, h * 0.45);
    canvas.drawPath(shacklePath, paint);

    final bodyRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.45, w * 0.8, h * 0.5),
      const Radius.circular(3),
    );
    canvas.drawRRect(bodyRRect, paint);

    canvas.drawCircle(
      Offset(w * 0.5, h * 0.68),
      w * 0.06,
      paint..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StarIcon extends StatelessWidget {
  final bool isDark;
  const _StarIcon({required this.isDark});
  @override
  Widget build(BuildContext context) => CustomPaint(
        size: const Size(26, 26),
        painter: _StarPainter(isDark: isDark),
      );
}

class _StarPainter extends CustomPainter {
  final bool isDark;
  _StarPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final itemColor = isDark ? primarylightColor : maroon;
    final paint = Paint()
      ..color = itemColor.withValues(alpha: 0.7)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cx = size.width / 2;
    final cy = size.height / 2;
    const points = 5;
    final outerR = size.width * 0.46;
    final innerR = size.width * 0.2;

    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = (i * 3.14159265 / points) - 3.14159265 / 2;
      final x = cx + r * _cos(angle);
      final y = cy + r * _sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  double _cos(double angle) => _mathCos(angle);
  double _sin(double angle) => _mathSin(angle);

  double _mathCos(double x) {
    x = x % (2 * 3.14159265);
    double result = 1;
    double term = 1;
    for (int i = 1; i <= 10; i++) {
      term *= -x * x / ((2 * i - 1) * (2 * i));
      result += term;
    }
    return result;
  }

  double _mathSin(double x) {
    x = x % (2 * 3.14159265);
    double result = x;
    double term = x;
    for (int i = 1; i <= 10; i++) {
      term *= -x * x / ((2 * i) * (2 * i + 1));
      result += term;
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CardIcon extends StatelessWidget {
  final bool isDark;
  const _CardIcon({required this.isDark});
  @override
  Widget build(BuildContext context) => CustomPaint(
        size: const Size(26, 26),
        painter: _CardPainter(isDark: isDark),
      );
}

class _CardPainter extends CustomPainter {
  final bool isDark;
  _CardPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final itemColor = isDark ? primarylightColor : maroon;
    final paint = Paint()
      ..color = itemColor.withValues(alpha: 0.7)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    final cardRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.05, h * 0.2, w * 0.9, h * 0.6),
      const Radius.circular(3),
    );
    canvas.drawRRect(cardRRect, paint);

    canvas.drawLine(
      Offset(w * 0.05, h * 0.42),
      Offset(w * 0.95, h * 0.42),
      paint,
    );

    canvas.drawRect(
      Rect.fromLTWH(w * 0.12, h * 0.54, w * 0.22, h * 0.14),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.62, h * 0.54, w * 0.22, h * 0.14),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
