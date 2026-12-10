import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../logic/clinic_query.dart';
import '../clinic_l10n.dart';

/// Result of the filter sheet.
class ClinicFilterChoice {
  const ClinicFilterChoice({required this.onlyOpen, required this.sortBy});

  final bool onlyOpen;

  /// `ClinicSort.name`.
  final String sortBy;
}

/// Opens the filter sheet; resolves to the chosen filters, or null if dismissed.
Future<ClinicFilterChoice?> showClinicFilterSheet(
  BuildContext context, {
  required bool onlyOpen,
  required String sortBy,
}) {
  return showModalBottomSheet<ClinicFilterChoice>(
    context: context,
    isScrollControlled: true,
    builder: (_) => ClinicFilterSheet(onlyOpen: onlyOpen, sortBy: sortBy),
  );
}

/// Filter sheet content: "Ouvert maintenant" switch + sort choice chips.
class ClinicFilterSheet extends StatefulWidget {
  const ClinicFilterSheet({
    super.key,
    required this.onlyOpen,
    required this.sortBy,
  });

  final bool onlyOpen;
  final String sortBy;

  @override
  State<ClinicFilterSheet> createState() => _ClinicFilterSheetState();
}

class _ClinicFilterSheetState extends State<ClinicFilterSheet> {
  late bool _onlyOpen = widget.onlyOpen;
  late ClinicSort _sort = ClinicSort.parse(widget.sortBy);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        20,
        4,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.filterTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _onlyOpen = false;
                    _sort = ClinicSort.nearest;
                  }),
                  child: Text(l10n.resetBtn),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.openNowFilter,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              value: _onlyOpen,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => setState(() => _onlyOpen = v),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.sortByLabel,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final sort in ClinicSort.values)
                  ChoiceChip(
                    label: Text(l10n.sortLabel(sort)),
                    selected: _sort == sort,
                    showCheckmark: false,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: _sort == sort
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _sort == sort ? Colors.white : AppColors.navy,
                    ),
                    onSelected: (_) => setState(() => _sort = sort),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              l10n.applyBtn,
              onPressed: () => Navigator.pop(
                context,
                ClinicFilterChoice(onlyOpen: _onlyOpen, sortBy: _sort.name),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
