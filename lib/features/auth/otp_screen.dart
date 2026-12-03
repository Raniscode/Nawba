import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/soft_card.dart';
import 'widgets/otp_code_boxes.dart';
import 'widgets/otp_keypad.dart';

/// SMS code verification (Stitch frame 2). Receives the phone as a String
/// route argument. Any 6 digits are accepted (dummy MVP).
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const _codeLength = 6;
  static const _resendDelay = 30;
  static const _pagePadding = 20.0;

  String code = '';
  int secondsLeft = 0;
  Timer? timer;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  /// "0550123456" -> "550 12 34 56" (shown after +213).
  static String formatPhone(String digits) {
    final local = digits.startsWith('0') ? digits.substring(1) : digits;
    if (local.length != 9) return local;
    return '${local.substring(0, 3)} ${local.substring(3, 5)} '
        '${local.substring(5, 7)} ${local.substring(7)}';
  }

  void _addDigit(String digit) {
    if (code.length >= _codeLength) return;
    setState(() => code += digit);
  }

  void _removeDigit() {
    if (code.isEmpty) return;
    setState(() => code = code.substring(0, code.length - 1));
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _resendCode() {
    if (secondsLeft > 0) return;
    setState(() => secondsLeft = _resendDelay);
    _showSnack('Nouveau code envoyé');
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => secondsLeft--);
      if (secondsLeft <= 0) t.cancel();
    });
  }

  void _confirm() {
    // AppState outlives logout: always start the patient shell on Cliniques.
    context.read<AppState>().setTab(0);
    Navigator.pushReplacementNamed(context, Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final phone = args is String ? args : '';
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            _pagePadding,
            8,
            _pagePadding,
            _pagePadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Retour',
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back, color: AppColors.navy),
                ),
              ),
              const SizedBox(height: 4),
              SoftCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: AppColors.softBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mark_email_unread_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Code de vérification', style: textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      'Nous avons envoyé un code à\n+213 ${formatPhone(phone)}',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.maybePop(context),
                      child: const Text('Modifier le numéro'),
                    ),
                    const SizedBox(height: 4),
                    OtpCodeBoxes(code: code, length: _codeLength),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: secondsLeft == 0 ? _resendCode : null,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: Text(
                        secondsLeft == 0
                            ? 'Renvoyer un nouveau code par SMS'
                            : 'Renvoyer dans 0:${secondsLeft.toString().padLeft(2, '0')}',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                'Confirmer et continuer',
                icon: Icons.check_circle_outline,
                onPressed: code.length == _codeLength ? _confirm : null,
              ),
              const SizedBox(height: 12),
              Material(
                color: AppColors.amberSoft,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _showSnack(
                    'Un appel vocal automatique va vous être passé.',
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(Icons.phone_in_talk, color: AppColors.amberDark),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              text: 'Problème de réception SMS ? ',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.navy,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Demandez un appel vocal automatique',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.amberDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OtpKeypad(onDigit: _addDigit, onBackspace: _removeDigit),
            ],
          ),
        ),
      ),
    );
  }
}
