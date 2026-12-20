import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/api_service.dart';
import '../../core/app_theme.dart';
import '../../widgets/tactile_widgets.dart';
import 'package:flutter/services.dart';

class QrScannerScreen extends StatefulWidget {
  final String eventId;
  final String eventTitle;

  const QrScannerScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
  });

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController();
  final _manualFormKey = GlobalKey<FormState>();
  final _manualCodeCtrl = TextEditingController();

  bool _processing = false;
  bool _torchOn = false;
  bool? _lastSuccess;
  String? _lastHeadline;
  String? _lastDetail;

  @override
  void dispose() {
    _scannerController.dispose();
    _manualCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyTicket(String rawCode) async {
    final code = rawCode.trim();
    if (_processing || code.length < 4) {
      return;
    }

    setState(() {
      _processing = true;
      _lastSuccess = null;
      _lastHeadline = null;
      _lastDetail = null;
    });

    try {
      final res = await ApiService.dio.post(
        '/events/${widget.eventId}/check-in',
        data: {'ticket_code': code},
      );
      final data = res.data;
      final rsvp = data is Map ? data['rsvp'] : null;
      final student = rsvp is Map ? (rsvp['user'] ?? rsvp['student']) : null;
      final studentName = student is Map
          ? (student['fullName'] ?? 'Verified Student').toString()
          : 'Verified Student';
      final rollNo = student is Map
          ? (student['rollNumber'] ?? '').toString()
          : '';

      if (mounted) {
        setState(() {
          _lastSuccess = true;
          _lastHeadline = 'Check-In Approved';
          _lastDetail = rollNo.isNotEmpty
              ? '$studentName ($rollNo) • $code'
              : '$studentName • $code';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _lastSuccess = false;
          _lastHeadline = 'Check-In Rejected';
          _lastDetail = ApiService.extractError(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _processing = false);
      }
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_processing || _lastSuccess != null) {
      return;
    }
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.trim().length >= 4) {
        _verifyTicket(value);
        break;
      }
    }
  }

  void _resetForNextScan() {
    setState(() {
      _lastSuccess = null;
      _lastHeadline = null;
      _lastDetail = null;
    });
  }

  Future<void> _openManualDialog() async {
    _manualCodeCtrl.clear();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Manual Ticket Check-In'),
        content: Form(
          key: _manualFormKey,
          child: TactileTextField(
            controller: _manualCodeCtrl,
            label: 'Ticket Code',
            hint: 'e.g., CP-A1B2C3D4',
            icon: Icons.confirmation_number_outlined,
            validator: (val) {
              final v = (val ?? '').trim();
              if (v.length < 4) {
                return 'Enter a valid ticket code (min 4 chars).';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.sageTeal,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (!_manualFormKey.currentState!.validate()) {
                return;
              }
              final code = _manualCodeCtrl.text.trim();
              Navigator.pop(ctx);
              _verifyTicket(code);
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkSlate,
      appBar: AppBar(
        backgroundColor: AppColors.darkSlate,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
        title: const Text('QR Gate Check-In'),
        actions: [
          IconButton(
            tooltip: 'Toggle Flashlight',
            icon: Icon(
              _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
            ),
            onPressed: () async {
              await _scannerController.toggleTorch();
              if (mounted) {
                setState(() => _torchOn = !_torchOn);
              }
            },
          ),
          IconButton(
            tooltip: 'Manual Code Entry',
            icon: const Icon(Icons.keyboard_alt_outlined),
            onPressed: _openManualDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.deepSlate,
            child: Text(
              widget.eventTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                MobileScanner(
                  controller: _scannerController,
                  onDetect: _onDetect,
                ),
                // Target viewfinder box
                Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: _lastSuccess == null
                          ? AppColors.mistLight
                          : _lastSuccess!
                          ? AppColors.success
                          : AppColors.danger,
                      width: 3.5,
                    ),
                  ),
                ),
                if (_processing)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const CircularProgressIndicator(color: Colors.white),
                  ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: Color(0xFFF7FBFB),
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: SafeArea(
              top: false,
              child: _lastSuccess == null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Point camera at the student QR pass',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkSlate,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Duplicate scans and unconfirmed tickets are automatically blocked.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.deepSlate,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TactileButton(
                          label: 'Enter Ticket Code Manually',
                          icon: Icons.keyboard_rounded,
                          color: AppColors.deepSlate,
                          onPressed: _openManualDialog,
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _lastSuccess!
                                  ? Icons.check_circle_rounded
                                  : Icons.error_rounded,
                              color: _lastSuccess!
                                  ? AppColors.success
                                  : AppColors.danger,
                              size: 32,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _lastHeadline ?? '',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: _lastSuccess!
                                          ? AppColors.success
                                          : AppColors.danger,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _lastDetail ?? '',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.darkSlate,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TactileButton(
                          label: 'Scan Next Student',
                          icon: Icons.qr_code_scanner_rounded,
                          onPressed: _resetForNextScan,
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
