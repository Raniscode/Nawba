import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/soft_card.dart';
import '../ticket/ticket_service.dart';
import 'clinic.dart';
import 'clinic_mock.dart';
import 'widgets/clinic_card.dart';

/// Clinic details + live queue + "Prendre un ticket" (Stitch frame 4).
/// Receives a [Clinic] as route argument (falls back to [ClinicMock.benali]).
class ClinicDetailScreen extends StatelessWidget {
  const ClinicDetailScreen({super.key});

  static const _pagePadding = 16.0;
  static const _gap = 14.0;

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Confirmation sheet. [screenContext] stays valid after the sheet closes,
  /// so the whole take-ticket chain runs with it, not with the sheet's.
  Future<void> _openConfirmSheet(BuildContext screenContext, Clinic clinic) {
    return showModalBottomSheet<void>(
      context: screenContext,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          20 + MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              clinic.name,
              textAlign: TextAlign.center,
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Votre numéro : #${clinic.nextTicket}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${clinic.waiting} patients en attente • ${clinic.eta}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              'Confirmer',
              icon: Icons.check,
              onPressed: () {
                Navigator.pop(sheetContext);
                if (!screenContext.mounted) return;
                screenContext.read<TicketService>().takeTicket(
                  clinicName: clinic.name,
                  specialty: clinic.specialty,
                );
                screenContext.read<AppState>().setTab(1);
                Navigator.popUntil(
                  screenContext,
                  ModalRoute.withName(Routes.home),
                );
              },
            ),
            TextButton(
              onPressed: () => Navigator.pop(sheetContext),
              child: const Text('Annuler'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final clinic = args is Clinic ? args : ClinicMock.benali;
    final paused = clinic.isPaused;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(
              clinic: clinic,
              onShare: () => _snack(context, 'Lien du cabinet copié'),
              onBookmark: () => _snack(context, 'Cabinet ajouté aux favoris'),
            ),
            Padding(
              padding: const EdgeInsets.all(_pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clinic.specialty.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    clinic.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (clinic.doctor.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      clinic.doctor,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                  const SizedBox(height: _gap),
                  SoftCard(
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.location_on_outlined,
                          text: clinic.address,
                        ),
                        if (clinic.hours.isNotEmpty) ...[
                          const Divider(height: 20, color: AppColors.border),
                          _InfoRow(icon: Icons.schedule, text: clinic.hours),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'État de la file en direct',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _StatTile(
                            label: 'En consultation',
                            value: '#${clinic.nowServing}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(
                            label: 'En attente',
                            value: '${clinic.waiting}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(
                            label: 'Attente estimée',
                            value: clinic.eta.replaceAll('~', ''),
                            caption:
                                'arrivée estimée ${clinic.estimatedArrival}',
                            highlight: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SoftCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        _KeyValue(
                          label: 'Prochain numéro délivré',
                          value: 'Ticket #${clinic.nextTicket}',
                        ),
                        const Divider(height: 18, color: AppColors.border),
                        _KeyValue(
                          label: 'Rythme moyen',
                          value: '${clinic.pace} / patient',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: _gap),
                  const InfoBanner(
                    icon: Icons.child_friendly_outlined,
                    title: 'Avis aux parents',
                    body: 'Présentez-vous au guichet 10 minutes avant votre tour avec le carnet de santé.',
                    tone: 'blue',
                  ),
                  const SizedBox(height: 10),
                  const InfoBanner(
                    icon: Icons.confirmation_number_outlined,
                    title: 'Un seul ticket actif par cabinet',
                    body: 'Vous pourrez annuler ou céder votre place depuis « Mon ticket ».',
                    tone: 'amber',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                paused
                    ? 'File en pause'
                    : 'Prendre un ticket (N° #${clinic.nextTicket})',
                icon: paused ? Icons.pause_circle_outline : null,
                onPressed: paused
                    ? null
                    : () => _openConfirmSheet(context, clinic),
              ),
              const SizedBox(height: 6),
              const Text(
                'Gratuit • Notification SMS et push en direct',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.clinic,
    required this.onShare,
    required this.onBookmark,
  });

  final Clinic clinic;
  final VoidCallback onShare;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final paused = clinic.isPaused;
    return Container(
      height: 190,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.navy],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Center(
              child: Icon(
                ClinicCard.iconFor(clinic.category),
                size: 72,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
            Positioned(
              left: 8,
              top: 4,
              child: _RoundIcon(
                icon: Icons.arrow_back,
                tooltip: 'Retour',
                onTap: () => Navigator.maybePop(context),
              ),
            ),
            Positioned(
              right: 8,
              top: 4,
              child: Row(
                children: [
                  _RoundIcon(
                    icon: Icons.ios_share,
                    tooltip: 'Partager',
                    onTap: onShare,
                  ),
                  const SizedBox(width: 8),
                  _RoundIcon(
                    icon: Icons.bookmark_border,
                    tooltip: 'Enregistrer',
                    onTap: onBookmark,
                  ),
                ],
              ),
            ),
            Positioned(
              left: 16,
              bottom: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: paused ? AppColors.amberSoft : AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  paused ? 'File en pause' : 'Guichet Ouvert',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: paused ? AppColors.amberDark : AppColors.teal,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, size: 20, color: AppColors.navy),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    this.caption,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String? caption;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: highlight ? AppColors.softBlue : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight ? AppColors.softBlue : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: highlight ? AppColors.primary : AppColors.navy,
              ),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(
              caption!,
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
          ),
        ),
      ],
    );
  }
}
