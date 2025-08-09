import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerPage extends StatefulWidget {
  final String? preFilledBarcode;

  const BarcodeScannerPage({super.key, this.preFilledBarcode});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  bool _scanned = false;
  String? _scannedCode;

  @override
  void initState() {
    super.initState();
    if (widget.preFilledBarcode != null) {
      _scanned = true;
      _scannedCode = widget.preFilledBarcode;
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_scanned) return;

    final barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final code = barcodes.first.rawValue ?? '';
      setState(() {
        _scanned = true;
        _scannedCode = code;
      });

      Navigator.pop(context, code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: const Text('امسح الباركود'),
        actions: [
          if (_scannedCode != null)
            IconButton(
              icon: const Icon(Icons.check_circle, color: Colors.green),
              tooltip: 'استخدام الباركود',
              onPressed: () {
                Navigator.pop(context, _scannedCode);
              },
            ),
        ],
      ),
      body: Stack(
        children: [
          if (!_scanned || widget.preFilledBarcode == null)
            MobileScanner(onDetect: _onDetect, fit: BoxFit.cover),

          // شاشة تأكيد بعد المسح
          if (_scannedCode != null)
            Container(
              color: Colors.black.withOpacity(0.5),
              alignment: Alignment.center,
              child: Card(
                elevation: 10,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: screenHeight * 0.5),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.qr_code_scanner,
                          size: 64,
                          color: Colors.teal,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'تم المسح بنجاح',
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.teal.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SelectableText(
                          _scannedCode!,
                          style: const TextStyle(
                            fontSize: 16,
                            fontFamily: 'monospace',
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.check),
                          label: const Text('استخدام هذا الباركود'),
                          onPressed: () {
                            Navigator.pop(context, _scannedCode);
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(40),
                            backgroundColor: Colors.teal,
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.replay),
                          label: const Text('إعادة المسح'),
                          onPressed: () {
                            setState(() {
                              _scanned = false;
                              _scannedCode = null;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(40),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
