import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/soft_card.dart';
import 'clinic.dart';
import 'clinic_mock.dart';
import 'clinic_query.dart';
import 'widgets/clinic_card.dart';
import 'widgets/clinic_filter_sheet.dart';

/// Clinics tab (Stitch frame 3): search, category chips, QR card, list.
class ClinicsScreen extends StatefulWidget {
  const ClinicsScreen({super.key});

  @override
  State<ClinicsScreen> createState() => _ClinicsScreenState();
}

class _ClinicsScreenState extends State<ClinicsScreen> {
  static const _pagePadding = 16.0;
  static const _gap = 14.0;

  final _searchController = TextEditingController();
  String query = '';
  String chip = ClinicQuery.allCategories;
  ClinicFilter filter = const ClinicFilter();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Clinic> get _visibleClinics => ClinicQuery.filter(
    ClinicMock.all,
    query: query,
    chip: chip,
    filter: filter,
  );

  void _reset() {
    _searchController.clear();
    setState(() {
      query = '';
      chip = ClinicQuery.allCategories;
      filter = const ClinicFilter();
    });
  }

  Future<void> _openFilter() async {
    final result = await showClinicFilterSheet(context, filter);
    if (result != null && mounted) setState(() => filter = result);
  }

  @override
  Widget build(BuildContext context) {
    final clinics = _visibleClinics;
    return Scaffold(
      body: Column(
        children: [
          const AppTopBar('Cliniques'),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(vertical: _pagePadding),
              children: [
                const _Padded(child: _LocationRow()),
                const SizedBox(height: 12),
                _Padded(child: _searchRow()),
                const SizedBox(height: _gap),
                const _Padded(child: _QrCard()),
                const SizedBox(height: _gap),
                _chips(),
                const SizedBox(height: _gap),
                if (clinics.isEmpty)
                  _Padded(child: _EmptyState(onReset: _reset))
                else
                  for (final clinic in clinics)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        _pagePadding,
                        0,
                        _pagePadding,
                        12,
                      ),
                      child: ClinicCard(clinic: clinic),
                    ),
                const SizedBox(height: 8),
                const _SyncFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchRow() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => query = value),
            decoration: InputDecoration(
              hintText: 'Médecin, spécialité ou lab',
              hintStyle: const TextStyle(
                fontSize: 13.5,
                color: AppColors.muted,
              ),
              hintMaxLines: 1,
              prefixIconConstraints: const BoxConstraints(minWidth: 40),
              prefixIcon: const Icon(Icons.search, color: AppColors.muted),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Effacer',
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => query = '');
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
            isLabelVisible: filter.isActive,
            smallSize: 10,
            backgroundColor: AppColors.orangeBtn,
            child: IconButton.filled(
              tooltip: 'Filtrer',
              onPressed: _openFilter,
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

  Widget _chips() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _pagePadding),
        itemCount: ClinicQuery.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final label = ClinicQuery.categories[i];
          final selected = label == chip;
          return ChoiceChip(
            label: Text(label),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) => setState(() => chip = label),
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
  const _LocationRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(Icons.near_me, size: 18, color: AppColors.primary),
        SizedBox(width: 6),
        Flexible(
          flex: 3,
          child: Text(
            'Alger Centre',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
        ),
        Icon(Icons.expand_more, size: 18, color: AppColors.navy),
        SizedBox(width: 8),
        Icon(Icons.circle, size: 8, color: AppColors.teal),
        SizedBox(width: 6),
        Flexible(
          flex: 2,
          child: Text(
            '42 cabinets actifs',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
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
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sur place au guichet ?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Scannez le QR pour entrer en file',
                  style: TextStyle(fontSize: 12.5, color: AppColors.muted),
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
            label: const Text(
              'Scanner',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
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
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 40, color: AppColors.muted),
          const SizedBox(height: 10),
          const Text(
            'Aucun cabinet trouvé',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Essayez un autre mot-clé ou une autre spécialité.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onReset,
            child: const Text('Réinitialiser la recherche'),
          ),
        ],
      ),
    );
  }
}

class _SyncFooter extends StatelessWidget {
  const _SyncFooter();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.sync, size: 14, color: AppColors.muted),
        SizedBox(width: 6),
        Flexible(
          child: Text(
            'Flux synchronisé • Réseau 3G/4G optimisé',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}
