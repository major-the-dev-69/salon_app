import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class AppQrScanner extends StatefulWidget {
  const AppQrScanner({
    super.key,
    required this.onDetect,
    this.height = 280,
  });

  final ValueChanged<String> onDetect;
  final double height;

  @override
  State<AppQrScanner> createState() => _AppQrScannerState();
}

class _AppQrScannerState extends State<AppQrScanner> {
  final MobileScannerController _controller = MobileScannerController();
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: MobileScanner(
          controller: _controller,
          onDetect: (capture) {
            if (_handled) return;
            final code = capture.barcodes.firstOrNull?.rawValue;
            if (code != null && code.isNotEmpty) {
              _handled = true;
              widget.onDetect(code);
            }
          },
        ),
      ),
    );
  }
}
