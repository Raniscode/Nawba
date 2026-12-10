import 'package:flutter/material.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/clinic_mock.dart';

/// Simulated QR scan (no camera). "Simuler le scan" waits 1.5 s, then opens
/// the Benali clinic detail, replacing this screen.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  static const _scanDelay = Duration(milliseconds: 1500);

  bool scanning = false;

  Future<void> _simulateScan() async {
    if (scanning) return;
    setState(() => scanning = true);
    await Future<void>.delayed(_scanDelay);
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      Routes.clinicDetail,
      arguments: ClinicMock.benali,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
                      const _ScanFrame(),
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

class _ScanFrame extends StatelessWidget {
  const _ScanFrame();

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
