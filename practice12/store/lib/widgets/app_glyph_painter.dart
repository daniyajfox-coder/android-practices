import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class AppGlyphPainter extends CustomPainter {
  const AppGlyphPainter({required this.index, required this.color});

  final int index;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.32;
    final left = center.dx - radius;
    final right = center.dx + radius;
    final top = center.dy - radius;
    final bottom = center.dy + radius;

    switch (index) {
      case 0:
        final path = Path();
        for (var point = 0; point < 10; point++) {
          final angle = -math.pi / 2 + point * math.pi / 5;
          final r = point.isEven ? radius : radius * 0.43;
          final offset = Offset(
            center.dx + r * math.cos(angle),
            center.dy + r * math.sin(angle),
          );
          if (point == 0) {
            path.moveTo(offset.dx, offset.dy);
          } else {
            path.lineTo(offset.dx, offset.dy);
          }
        }
        canvas.drawPath(path..close(), fill);
        break;
      case 1:
        canvas.drawCircle(center, radius, stroke);
        canvas.drawCircle(center, radius * 0.35, fill);
        break;
      case 2:
        final rect = Rect.fromLTRB(left, top, right, bottom);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(radius * 0.22)),
          stroke,
        );
        _drawCheck(canvas, center, radius, stroke);
        break;
      case 3:
        canvas.drawLine(
          Offset(center.dx, top),
          Offset(center.dx, bottom),
          stroke,
        );
        canvas.drawLine(
          Offset(left, center.dy),
          Offset(right, center.dy),
          stroke,
        );
        break;
      case 4:
        final path = Path()
          ..moveTo(center.dx, top)
          ..lineTo(right, bottom)
          ..lineTo(left, bottom)
          ..close();
        canvas.drawPath(path, fill);
        break;
      case 5:
        final path = Path()
          ..moveTo(center.dx, bottom)
          ..cubicTo(left - radius * 0.2, center.dy, left, top, center.dx, top)
          ..cubicTo(
            right,
            top,
            right + radius * 0.2,
            center.dy,
            center.dx,
            bottom,
          );
        canvas.drawPath(path, fill);
        break;
      case 6:
        final path = Path()
          ..moveTo(center.dx, top)
          ..lineTo(right, center.dy)
          ..lineTo(center.dx, bottom)
          ..lineTo(left, center.dy)
          ..close();
        canvas.drawPath(path, stroke);
        break;
      case 7:
        final path = Path();
        for (var point = 0; point < 6; point++) {
          final angle = point * math.pi / 3;
          final offset = Offset(
            center.dx + radius * math.cos(angle),
            center.dy + radius * math.sin(angle),
          );
          if (point == 0) {
            path.moveTo(offset.dx, offset.dy);
          } else {
            path.lineTo(offset.dx, offset.dy);
          }
        }
        canvas.drawPath(path..close(), stroke);
        break;
      case 8:
        canvas.drawLine(
          Offset(left, center.dy),
          Offset(right, center.dy),
          stroke,
        );
        canvas.drawLine(
          Offset(right - radius * 0.45, top + radius * 0.45),
          Offset(right, center.dy),
          stroke,
        );
        canvas.drawLine(
          Offset(right - radius * 0.45, bottom - radius * 0.45),
          Offset(right, center.dy),
          stroke,
        );
        break;
      case 9:
        _drawCheck(canvas, center, radius, stroke);
        break;
      case 10:
        final path = Path()
          ..moveTo(left - 2, center.dy)
          ..lineTo(center.dx, top)
          ..lineTo(right + 2, center.dy)
          ..lineTo(right, center.dy)
          ..lineTo(right, bottom)
          ..lineTo(left, bottom)
          ..lineTo(left, center.dy)
          ..close();
        canvas.drawPath(path, stroke);
        break;
      case 11:
        final path = Path()
          ..moveTo(center.dx, top)
          ..lineTo(right, top + radius * 0.35)
          ..lineTo(right - radius * 0.12, center.dy + radius * 0.42)
          ..lineTo(center.dx, bottom)
          ..lineTo(left + radius * 0.12, center.dy + radius * 0.42)
          ..lineTo(left, top + radius * 0.35)
          ..close();
        canvas.drawPath(path, stroke);
        break;
      case 12:
        final path = Path()
          ..moveTo(center.dx + radius * 0.15, top)
          ..lineTo(left + radius * 0.12, center.dy + radius * 0.08)
          ..lineTo(center.dx, center.dy + radius * 0.08)
          ..lineTo(center.dx - radius * 0.12, bottom)
          ..lineTo(right - radius * 0.10, center.dy - radius * 0.12)
          ..lineTo(center.dx, center.dy - radius * 0.12)
          ..close();
        canvas.drawPath(path, fill);
        break;
      case 13:
        canvas.drawLine(Offset(left, top), Offset(left, bottom), stroke);
        final flag = Path()
          ..moveTo(left, top)
          ..lineTo(right, top + radius * 0.15)
          ..lineTo(center.dx + radius * 0.1, center.dy)
          ..lineTo(left, center.dy - radius * 0.05);
        canvas.drawPath(flag, stroke);
        break;
      case 14:
        final leaf = Path()
          ..moveTo(left, bottom)
          ..cubicTo(left, top, right, top, right, bottom)
          ..cubicTo(center.dx, bottom, left, bottom, left, bottom)
          ..close();
        canvas.drawPath(leaf, stroke);
        canvas.drawLine(Offset(left, bottom), Offset(right, top), stroke);
        break;
      case 15:
        final rect = Rect.fromLTRB(
          left + radius * 0.12,
          center.dy - radius * 0.55,
          right - radius * 0.12,
          bottom,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(radius * 0.12)),
          stroke,
        );
        final handle = Path()
          ..moveTo(center.dx - radius * 0.35, center.dy - radius * 0.35)
          ..quadraticBezierTo(
            center.dx,
            top - radius * 0.2,
            center.dx + radius * 0.35,
            center.dy - radius * 0.35,
          );
        canvas.drawPath(handle, stroke);
        break;
      case 16:
        canvas.drawRect(Rect.fromLTRB(left, center.dy, right, bottom), stroke);
        canvas.drawLine(
          Offset(center.dx, center.dy),
          Offset(center.dx, bottom),
          stroke,
        );
        canvas.drawLine(
          Offset(left, center.dy + radius * 0.28),
          Offset(right, center.dy + radius * 0.28),
          stroke,
        );
        canvas.drawCircle(
          Offset(center.dx - radius * 0.22, center.dy - radius * 0.18),
          radius * 0.24,
          stroke,
        );
        canvas.drawCircle(
          Offset(center.dx + radius * 0.22, center.dy - radius * 0.18),
          radius * 0.24,
          stroke,
        );
        break;
      case 17:
        final bell = Path()
          ..moveTo(left, bottom - radius * 0.08)
          ..quadraticBezierTo(
            left + radius * 0.25,
            center.dy,
            center.dx - radius * 0.35,
            top,
          )
          ..quadraticBezierTo(
            center.dx,
            top - radius * 0.2,
            center.dx + radius * 0.35,
            top,
          )
          ..quadraticBezierTo(
            right - radius * 0.25,
            center.dy,
            right,
            bottom - radius * 0.08,
          )
          ..close();
        canvas.drawPath(bell, stroke);
        canvas.drawLine(
          Offset(left, bottom - radius * 0.08),
          Offset(right, bottom - radius * 0.08),
          stroke,
        );
        canvas.drawCircle(Offset(center.dx, bottom), radius * 0.1, fill);
        break;
      case 18:
        canvas.drawCircle(
          Offset(center.dx, top + radius * 0.25),
          radius * 0.28,
          stroke,
        );
        final body = Path()
          ..moveTo(left, bottom)
          ..quadraticBezierTo(left, center.dy, center.dx, center.dy)
          ..quadraticBezierTo(right, center.dy, right, bottom);
        canvas.drawPath(body, stroke);
        break;
      default:
        canvas.drawCircle(center, radius * 0.72, stroke);
        canvas.drawLine(
          Offset(center.dx + radius * 0.48, center.dy + radius * 0.48),
          Offset(right + radius * 0.25, bottom + radius * 0.25),
          stroke,
        );
    }
  }

  void _drawCheck(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path()
      ..moveTo(center.dx - radius * 0.55, center.dy)
      ..lineTo(center.dx - radius * 0.12, center.dy + radius * 0.42)
      ..lineTo(center.dx + radius * 0.62, center.dy - radius * 0.48);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant AppGlyphPainter oldDelegate) {
    return oldDelegate.index != index || oldDelegate.color != color;
  }
}
