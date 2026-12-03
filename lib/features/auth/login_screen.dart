import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/soft_card.dart';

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

  bool get _isPhoneValid => _isValidPhone(_phoneController.text);

  static bool _isValidPhone(String digits) =>
      digits.length == 9 || digits.length == 10;

  void _sendCode() {
    Navigator.pushNamed(
      context,
      Routes.otp,
      arguments: _phoneController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(_pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: _NetworkBadge(),
              ),
              const SizedBox(height: 28),
              const Center(child: AppLogo(size: 72, showText: false)),
              const SizedBox(height: 14),
              Text(
                'Nawba',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Ne perdez plus votre temps en salle d\'attente',
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(height: 1.2),
              ),
              const SizedBox(height: 8),
              Text(
                'Prenez votre ticket à distance et suivez la file en temps réel.',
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
                            'Connexion rapide',
                            style: textTheme.titleMedium,
                          ),
                        ),
                        const Icon(
                          Icons.verified_user,
                          size: 14,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Sécurisé',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.teal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: _gap),
                    const Text(
                      'Numéro de téléphone portable',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 10,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                        letterSpacing: 0.5,
                      ),
                      decoration: const InputDecoration(
                        counterText: '',
                        hintText: '0550 12 34 56',
                        prefixIcon: _PhonePrefix(),
                      ),
                      onSubmitted: (_) {
                        if (_isPhoneValid) _sendCode();
                      },
                    ),
                    const SizedBox(height: _gap),
                    PrimaryButton(
                      'Recevoir le code',
                      icon: Icons.sms_outlined,
                      onPressed: _isPhoneValid ? _sendCode : null,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Un code à 6 chiffres vous sera envoyé par SMS. '
                      'Aucun mot de passe à retenir.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: _gap),
              const InfoBanner(
                icon: Icons.family_restroom,
                title: 'Pour vous ou vos proches',
                body:
                    'Prenez un ticket pour un enfant ou un parent avec le même numéro.',
                tone: 'teal',
              ),
              const SizedBox(height: 20),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.apartment, size: 16, color: AppColors.muted),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Plus de 140 cabinets & cliniques connectés aujourd\'hui',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: () => Navigator.pushNamed(context, Routes.staff),
                  icon: const Icon(Icons.badge_outlined, size: 18),
                  label: const Text('Accès Secrétariat'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NetworkBadge extends StatelessWidget {
  const _NetworkBadge();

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
          const Text(
            'Réseau Médical Algérie',
            style: TextStyle(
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
      padding: const EdgeInsets.only(left: 14, right: 10),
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
