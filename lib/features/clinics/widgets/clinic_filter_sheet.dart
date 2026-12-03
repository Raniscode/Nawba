import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../clinic_query.dart';

/// Opens the filter sheet; resolves to the chosen filter, or null if dismissed.
Future<ClinicFilter?> showClinicFilterSheet(
  BuildContext context,
  ClinicFilter initial,
) {
  return showModalBottomSheet<ClinicFilter>(
    context: context,
    isScrollControlled: true,
    builder: (_) => ClinicFilterSheet(initial: initial),
  );
}

/// Filter sheet content: "Ouvert maintenant" switch + sort choice chips.
class ClinicFilterSheet extends StatefulWidget {
  const ClinicFilterSheet({super.key, required this.initial});

  final ClinicFilter initial;

  @override
  State<ClinicFilterSheet> createState() => _ClinicFilterSheetState();
}

class _ClinicFilterSheetState extends State<ClinicFilterSheet> {
  late bool _openNow = widget.initial.openNow;
  late ClinicSort _sort = widget.initial.sort;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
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
                    'Filtrer',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _openNow = false;
                    _sort = ClinicSort.nearest;
                  }),
                  child: const Text('Réinitialiser'),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Ouvert maintenant',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              value: _openNow,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => setState(() => _openNow = v),
            ),
            const SizedBox(height: 8),
            const Text(
              'Trier par',
              style: TextStyle(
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
                    label: Text(sort.label),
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
              'Appliquer',
              onPressed: () => Navigator.pop(
                context,
                ClinicFilter(openNow: _openNow, sort: _sort),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
