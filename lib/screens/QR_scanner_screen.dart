import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerView extends StatefulWidget {
  const QRScannerView({super.key});

  @override
  State<QRScannerView> createState() => _QRScannerViewState();
}

class _QRScannerViewState extends State<QRScannerView> {
  final _controller = MobileScannerController();
  bool _procesando = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR')),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              controller: _controller,
              onDetect: (capture) async {
                if (_procesando) return;
                setState(() => _procesando = true);

                final barcode = capture.barcodes.firstOrNull;
                if (barcode?.rawValue == null) return;

                _controller.stop();
              },
            ),
          ),
          if (_procesando) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}
