import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/return_result.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/my_progress_button.dart';
import '../../../../core/widgets/my_snack_bar.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/logic/navigation_cubit.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_state.dart';
import '../widgets/otp_code_boxes.dart';
import '../widgets/otp_keypad.dart';

/// SMS code verification (Stitch frame 2). Receives the phone as a String
/// route argument. Any 6 digits are accepted (simulated SMS).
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

  String get _phone {
    final args = ModalRoute.of(context)?.settings.arguments;
    return args is String ? args : '';
  }

  /// "0550123456" -> "+213 550 12 34 56".
  static String formatPhone(String digits) {
    final local = digits.startsWith('0') ? digits.substring(1) : digits;
    if (local.length != 9) return '+213 $local';
    return '+213 ${local.substring(0, 3)} ${local.substring(3, 5)} '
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

  Future<void> _resendCode(AppLocalizations l10n) async {
    if (secondsLeft > 0) return;
    setState(() => secondsLeft = _resendDelay);
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => secondsLeft--);
      if (secondsLeft <= 0) t.cancel();
    });
    await context.read<AuthCubit>().sendOtp(_phone);
    if (!mounted) return;
    MySnackBar.show(
      context,
      ReturnResult(state: true, message: l10n.codeResent),
    );
  }

  Future<ReturnResult> _confirm() {
    return context.read<AuthCubit>().verifyOtp(_phone, code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final twoDigits = secondsLeft.toString().padLeft(2, '0');

    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          (ModalRoute.of(context)?.isCurrent ?? false) &&
          current is AuthAuthenticated,
      listener: (context, state) {
        // NavigationCubit outlives logout: always open the shell on Cliniques.
        context.read<NavigationCubit>().setTab(0);
        Navigator.pushNamedAndRemoveUntil(context, Routes.home, (r) => false);
      },
      builder: (context, state) => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              _pagePadding,
              8,
              _pagePadding,
              _pagePadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    tooltip: l10n.backTooltip,
                    onPressed: () => Navigator.maybePop(context),
                    icon: const BackButtonIcon(),
                    color: AppColors.navy,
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
                      Text(l10n.otpTitle, style: textTheme.titleLarge),
                      const SizedBox(height: 6),
                      Text(
                        l10n.otpSentTo(formatPhone(_phone)),
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.maybePop(context),
                        child: Text(l10n.changeNumberBtn),
                      ),
                      const SizedBox(height: 4),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: OtpCodeBoxes(code: code, length: _codeLength),
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: secondsLeft == 0
                            ? () => _resendCode(l10n)
                            : null,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(
                          secondsLeft == 0
                              ? l10n.resendCodeBtn
                              : l10n.resendIn(twoDigits),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                MyProgressButton(
                  label: l10n.confirmContinueBtn,
                  icon: Icons.check_circle_outline,
                  onPressed: code.length == _codeLength ? _confirm : null,
                ),
                const SizedBox(height: 12),
                Material(
                  color: AppColors.amberSoft,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => MySnackBar.show(
                      context,
                      ReturnResult(state: true, message: l10n.voiceCallSnack),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.phone_in_talk,
                            color: AppColors.amberDark,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                text: l10n.smsProblem,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.navy,
                                ),
                                children: [
                                  TextSpan(
                                    text: l10n.smsProblemAction,
                                    style: const TextStyle(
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
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: OtpKeypad(
                    onDigit: _addDigit,
                    onBackspace: _removeDigit,
                    eraseLabel: l10n.eraseLabel,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
