// A QR code, drawn dark on white with the margin scanners need.
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

/// [data] as a QR code, [size] wide and high.
class QrView extends StatelessWidget {
  const QrView({super.key, required this.data, required this.size});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    final image = QrImage(QrCode(payload: QrPayload.fromString(data)));
    return Semantics(
      label: data,
      image: true,
      child: CustomPaint(size: Size.square(size), painter: _QrPainter(image)),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter(this.image);

  final QrImage image;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    // Four modules of white around it, as the standard asks.
    final count = image.moduleCount + 8;
    final module = size.width / count;
    final dark = Paint()..color = Colors.black;
    for (var row = 0; row < image.moduleCount; row++) {
      for (var col = 0; col < image.moduleCount; col++) {
        if (!image.isDark(row, col)) continue;
        canvas.drawRect(
          // Slightly larger, so neighbours leave no hairline between them.
          Rect.fromLTWH(
            (col + 4) * module,
            (row + 4) * module,
            module + 0.5,
            module + 0.5,
          ),
          dark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.image != image;
}
