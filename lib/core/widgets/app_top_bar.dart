import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import 'app_logo.dart';

/// Patient top bar: logo, subtitle and a round avatar opening the profile.
/// Place it as the first child of a screen's body; it handles the status bar.
///
/// `AppTopBar('Cliniques')`
class AppTopBar extends StatelessWidget {
  const AppTopBar(this.subtitle, {super.key});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 10),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              const AppLogo(),
              const SizedBox(width: 10),
              Container(width: 1, height: 18, color: AppColors.border),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label:
                    AppLocalizations.of(context)?.profileTooltip ??
                    'Mon profil',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pushNamed(context, Routes.profile),
                  child: const CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.softBlue,
                    child: Icon(
                      Icons.person,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
