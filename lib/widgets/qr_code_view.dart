import 'package:flutter/material.dart';
import 'package:longyunvpn/common/qr_encoder.dart';

/// Renders [data] as an offline scannable QR code on a high-contrast white card,
/// or returns [SizedBox.shrink] when [data] exceeds QR Version 10 capacity.
class QrCodeView extends StatelessWidget {
  final String data;
  final double size;

  const QrCodeView({
    super.key,
    required this.data,
    this.size = 188,
  });

  @override
  Widget build(BuildContext context) {
    final matrix = QrMatrix.encode(data);
    if (matrix == null) return const SizedBox.shrink();
    return Center(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(painter: _QrPainter(matrix)),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  final QrMatrix matrix;

  _QrPainter(this.matrix);

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = Colors.white;
    final fg = Paint()..color = Colors.black;
    canvas.drawRect(Offset.zero & size, bg);

    const quiet = 2;
    final totalModules = matrix.size + quiet * 2;
    final moduleSize = size.width / totalModules;

    for (var r = 0; r < matrix.size; r++) {
      for (var c = 0; c < matrix.size; c++) {
        if (!matrix.modules[r][c]) continue;
        canvas.drawRect(
          Rect.fromLTWH(
            (c + quiet) * moduleSize,
            (r + quiet) * moduleSize,
            moduleSize + 0.25,
            moduleSize + 0.25,
          ),
          fg,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) =>
      oldDelegate.matrix != matrix;
}
