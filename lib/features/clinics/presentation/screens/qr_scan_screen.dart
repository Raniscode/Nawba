import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/models/return_result.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/my_snack_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/clinic.dart';
import '../../data/models/clinic_mock.dart';
import '../../logic/clinics_cubit.dart';

/// QR scan: live camera (mobile_scanner) on phones, plus "Simuler le scan"
/// as a fallback. Accepts `clinic_benali` or `nawba://clinic/clinic_benali`
/// and replaces itself with that clinic's detail screen.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  /// mobile_scanner has no Windows/Linux implementation.
  static bool get cameraSupported =>
      kIsWeb || Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  static const _scanDelay = Duration(milliseconds: 1500);

  final MobileScannerController? _scannerController =
      QrScanScreen.cameraSupported
      ? MobileScannerController(
          detectionSpeed: DetectionSpeed.noDuplicates,
          formats: const [BarcodeFormat.qrCode],
        )
      : null;

  bool scanning = false;
  bool _handled = false;
  String? _lastUnknown;

  @override
  void dispose() {
    _scannerController?.dispose();
    super.dispose();
  }

  Future<void> _openClinic(Clinic clinic) async {
    _handled = true;
    await _scannerController?.stop();
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      Routes.clinicDetail,
      arguments: clinic,
    );
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled || scanning) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || raw.isEmpty) continue;
      final clinic = context.read<ClinicsCubit>().findByQr(raw);
      if (clinic != null) {
        _openClinic(clinic);
        return;
      }
      if (raw != _lastUnknown) {
        _lastUnknown = raw;
        MySnackBar.show(
          context,
          ReturnResult(
            state: false,
            message: AppLocalizations.of(context)!.unknownQr,
          ),
        );
      }
    }
  }

  Future<void> _simulateScan() async {
    if (scanning || _handled) return;
    setState(() => scanning = true);
    await Future<void>.delayed(_scanDelay);
    if (!mounted) return;
    final clinic =
        context.read<ClinicsCubit>().findByQr(ClinicMock.benali.id) ??
        ClinicMock.benali;
    await _openClinic(clinic);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = _scannerController;
    return Scaffold(
      backgroundColor: AppColors.scanBg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconButton(
                tooltip: l10n.closeTooltip,
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ScanFrame(
                        camera: controller == null
                            ? null
                            : MobileScanner(
                                controller: controller,
                                onDetect: _onDetect,
                                errorBuilder: (context, error, child) =>
                                    _CameraError(l10n.cameraUnavailable),
                              ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.qrInstruction,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      if (controller == null) ...[
                        const SizedBox(height: 8),
                        Text(
                          l10n.cameraUnavailable,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24),
              child: scanning
                  ? const SizedBox(
                      height: 52,
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    )
                  : PrimaryButton(
                      l10n.simulateScanBtn,
                      icon: Icons.qr_code_scanner,
                      onPressed: _simulateScan,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black26,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _ScanFrame extends StatelessWidget {
  const _ScanFrame({this.camera});

  /// Live preview shown inside the corners (null: placeholder icon).
  final Widget? camera;

  static const _size = 240.0;
  static const _corner = 36.0;
  static const _thickness = 4.0;

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(color: Colors.white, width: _thickness);
    Widget corner(Border border, BorderRadius radius) => Container(
      width: _corner,
      height: _corner,
      decoration: BoxDecoration(border: border, borderRadius: radius),
    );
    const r = Radius.circular(14);
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        children: [
          if (camera != null)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: camera,
              ),
            )
          else
            Center(
              child: Icon(
                Icons.qr_code_2,
                size: 110,
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
          Positioned(
            left: 0,
            top: 0,
            child: corner(
              const Border(top: side, left: side),
              const BorderRadius.only(topLeft: r),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: corner(
              const Border(top: side, right: side),
              const BorderRadius.only(topRight: r),
            ),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: corner(
              const Border(bottom: side, left: side),
              const BorderRadius.only(bottomLeft: r),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: corner(
              const Border(bottom: side, right: side),
              const BorderRadius.only(bottomRight: r),
            ),
          ),
        ],
      ),
    );
  }
}
