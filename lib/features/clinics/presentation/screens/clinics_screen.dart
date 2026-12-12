import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/clinic.dart';
import '../../data/repositories/clinics_repo.dart';
import '../../logic/clinic_query.dart';
import '../../logic/clinics_cubit.dart';
import '../../logic/clinics_state.dart';
import '../clinic_l10n.dart';
import '../widgets/clinic_card.dart';
import '../widgets/clinic_filter_sheet.dart';

/// Clinics tab (Stitch frame 3): search, category chips, QR card, list.
class ClinicsScreen extends StatefulWidget {
  const ClinicsScreen({super.key});

  @override
  State<ClinicsScreen> createState() => _ClinicsScreenState();
}

class _ClinicsScreenState extends State<ClinicsScreen> {
  static const _pagePadding = 16.0;
  static const _gap = 14.0;

  late final _searchController = TextEditingController(
    text: context.read<ClinicsCubit>().state.query,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reset() {
    _searchController.clear();
    context.read<ClinicsCubit>().resetFilters();
  }

  Future<void> _openFilter(ClinicsState state) async {
    final cubit = context.read<ClinicsCubit>();
    final result = await showClinicFilterSheet(
      context,
      onlyOpen: state.onlyOpen,
      sortBy: state.sortBy,
    );
    if (result != null) {
      cubit.applyFilters(onlyOpen: result.onlyOpen, sortBy: result.sortBy);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(l10n.clinicsTitle),
          Expanded(
            child: BlocBuilder<ClinicsCubit, ClinicsState>(
              builder: (context, state) {
                final clinics = state.visibleClinics;
                final openCount = state.allClinics
                    .where((c) => !c.isPaused)
                    .length;
                return RefreshIndicator(
                  onRefresh: () => context.read<ClinicsCubit>().loadClinics(),
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.symmetric(vertical: _pagePadding),
                    children: [
                      _Padded(child: _LocationRow(openCount: openCount)),
                      const SizedBox(height: 12),
                      _Padded(child: _searchRow(state)),
                      const SizedBox(height: _gap),
                      const _Padded(child: _QrCard()),
                      const SizedBox(height: _gap),
                      _chips(state),
                      const SizedBox(height: _gap),
                      if (state.source == ClinicsSource.cache)
                        const _Padded(child: _OfflineBanner()),
                      ..._body(state, clinics),
                      const SizedBox(height: 8),
                      const _SyncFooter(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _body(ClinicsState state, List<Clinic> clinics) {
    final busy =
        state.status == ClinicsStatus.initial ||
        state.status == ClinicsStatus.loading;
    if (busy && state.allClinics.isEmpty) {
      return const [_Padded(child: _LoadingState())];
    }
    if (state.status == ClinicsStatus.error && state.allClinics.isEmpty) {
      return [
        _Padded(
          child: _ErrorState(
            onRetry: () => context.read<ClinicsCubit>().loadClinics(),
          ),
        ),
      ];
    }
    if (clinics.isEmpty) {
      return [_Padded(child: _EmptyState(onReset: _reset))];
    }
    return [
      for (final clinic in clinics)
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            _pagePadding,
            0,
            _pagePadding,
            12,
          ),
          child: ClinicCard(clinic: clinic),
        ),
    ];
  }

  Widget _searchRow(ClinicsState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ClinicsCubit>();
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: cubit.setSearchQuery,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              hintStyle: const TextStyle(
                fontSize: 13.5,
                color: AppColors.muted,
              ),
              hintMaxLines: 1,
              prefixIconConstraints: const BoxConstraints(minWidth: 40),
              prefixIcon: const Icon(Icons.search, color: AppColors.muted),
              suffixIcon: state.query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.clearTooltip,
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        cubit.setSearchQuery('');
                      },
                    ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 52,
          height: 52,
          child: Badge(
            isLabelVisible: state.hasActiveFilter,
            smallSize: 10,
            backgroundColor: AppColors.orangeBtn,
            child: IconButton.filled(
              tooltip: l10n.filterTooltip,
              onPressed: () => _openFilter(state),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.tune),
            ),
          ),
        ),
      ],
    );
  }

  Widget _chips(ClinicsState state) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _pagePadding),
        itemCount: ClinicQuery.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final category = ClinicQuery.categories[i];
          final selected = category == state.selectedCategory;
          return ChoiceChip(
            label: Text(l10n.categoryLabel(category)),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) =>
                context.read<ClinicsCubit>().setCategory(category),
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surface,
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
            labelStyle: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.navy,
            ),
          );
        },
      ),
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: _ClinicsScreenState._pagePadding,
      ),
      child: child,
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.openCount});

  final int openCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        const Icon(Icons.near_me, size: 18, color: AppColors.primary),
        const SizedBox(width: 6),
        Flexible(
          flex: 3,
          child: Text(
            l10n.locationLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
        ),
        const Icon(Icons.expand_more, size: 18, color: AppColors.navy),
        const SizedBox(width: 8),
        const Icon(Icons.circle, size: 8, color: AppColors.teal),
        const SizedBox(width: 6),
        Flexible(
          flex: 2,
          child: Text(
            l10n.activeClinics(openCount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

class _QrCard extends StatelessWidget {
  const _QrCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SoftCard(
      color: AppColors.softBlue,
      borderColor: AppColors.softBlue,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.qr_code_2, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.qrCardTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.qrCardBody,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: () => Navigator.pushNamed(context, Routes.qrScan),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.qr_code_scanner, size: 18),
            label: Text(
              l10n.scanQrBtn,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 12),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.amberSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, size: 18, color: AppColors.amberDark),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.offlineCacheBanner,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.amberDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.loadingClinics,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          const Icon(Icons.wifi_off, size: 40, color: AppColors.muted),
          const SizedBox(height: 10),
          Text(
            l10n.loadErrorTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: Text(l10n.loadErrorRetry)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 40, color: AppColors.muted),
          const SizedBox(height: 10),
          Text(
            l10n.emptyClinicsTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.emptyClinicsBody,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onReset, child: Text(l10n.resetSearchBtn)),
        ],
      ),
    );
  }
}

class _SyncFooter extends StatelessWidget {
  const _SyncFooter();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.sync, size: 14, color: AppColors.muted),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            AppLocalizations.of(context)!.syncFooter,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}
