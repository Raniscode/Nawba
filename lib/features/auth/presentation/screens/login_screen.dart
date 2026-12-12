import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/return_result.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/my_progress_button.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_state.dart';

/// Welcome + phone login (Stitch frame 1).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _pagePadding = 20.0;
  static const _gap = 16.0;

  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  bool get _isPhoneValid {
    final length = _phoneController.text.length;
    return length == 9 || length == 10;
  }

  Future<ReturnResult> _sendCode() {
    return context.read<AuthCubit>().sendOtp(_phoneController.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          (ModalRoute.of(context)?.isCurrent ?? false) &&
          current is AuthCodeSent,
      listener: (context, state) {
        if (state is AuthCodeSent) {
          Navigator.pushNamed(context, Routes.otp, arguments: state.phone);
        }
      },
      builder: (context, state) => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(_pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _NetworkBadge(label: l10n.networkBadge),
                ),
                const SizedBox(height: 28),
                const Center(child: AppLogo(size: 72, showText: false)),
                const SizedBox(height: 14),
                Text(
                  l10n.appTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.heroHeadline,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(height: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.heroSubtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 24),
                SoftCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.quickLoginTitle,
                              style: textTheme.titleMedium,
                            ),
                          ),
                          const Icon(
                            Icons.verified_user,
                            size: 14,
                            color: AppColors.teal,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.secureLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.teal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: _gap),
                      Text(
                        l10n.phoneLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Phone numbers always read left-to-right, also in AR.
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: TextField(
                          controller: _phoneController,
                          enabled: state is! AuthLoading,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          maxLength: 10,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                            letterSpacing: 0.5,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: l10n.phoneHint,
                            prefixIcon: const _PhonePrefix(),
                          ),
                        ),
                      ),
                      const SizedBox(height: _gap),
                      MyProgressButton(
                        label: l10n.getCodeBtn,
                        icon: Icons.sms_outlined,
                        onPressed: _isPhoneValid ? _sendCode : null,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.smsNote,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: _gap),
                InfoBanner(
                  icon: Icons.family_restroom,
                  title: l10n.familyTitle,
                  body: l10n.familyBody,
                  tone: 'teal',
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.apartment,
                      size: 16,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.clinicsCountFooter,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: () => Navigator.pushNamed(context, Routes.staff),
                    icon: const Icon(Icons.badge_outlined, size: 18),
                    label: Text(l10n.staffAccessBtn),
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

class _NetworkBadge extends StatelessWidget {
  const _NetworkBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.teal,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhonePrefix extends StatelessWidget {
  const _PhonePrefix();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🇩🇿', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          const Text(
            '+213',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(width: 10),
          Container(width: 1, height: 22, color: AppColors.border),
        ],
      ),
    );
  }
}
