import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../../core/models/return_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/my_progress_button.dart';
import '../../data/logic/staff_queue_cubit.dart';

class WalkInSheet extends StatefulWidget {
  const WalkInSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<StaffQueueCubit>(),
        child: const WalkInSheet(),
      ),
    );
  }

  @override
  State<WalkInSheet> createState() => _WalkInSheetState();
}

class _WalkInSheetState extends State<WalkInSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedSpecialty = 'Médecine Générale';
  bool _isPriority = false;

  static const List<String> _specialties = [
    'Médecine Générale',
    'Cardiologie',
    'Pédiatrie',
    'Dermatologie',
    'Ophtalmologie',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              l10n.walkinBtn,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.patientNameLabel,
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return l10n.requiredFieldError;
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _selectedSpecialty,
              decoration: InputDecoration(
                labelText: l10n.specialtyLabel,
                prefixIcon: const Icon(Icons.medical_services_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: _specialties
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedSpecialty = val);
              },
            ),
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsetsDirectional.zero,
              title: Text(
                l10n.priorityBtn,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(l10n.urgentPrioritySubtitle),
              value: _isPriority,
              activeColor: AppColors.red,
              onChanged: (val) => setState(() => _isPriority = val),
            ),
            const SizedBox(height: 16),
            MyProgressButton(
              label: l10n.confirmBtn,
              icon: Icons.person_add_alt_1_rounded,
              onPressed: () async {
                if (!_formKey.currentState!.validate()) {
                  return const ReturnResult(state: false, message: '');
                }
                final res = await context.read<StaffQueueCubit>().addWalkIn(
                  patientName: _nameController.text,
                  specialty: _selectedSpecialty,
                  isPriority: _isPriority,
                );
                if (res.state && context.mounted) {
                  Navigator.of(context).pop();
                }
                return res;
              },
            ),
          ],
        ),
      ),
    );
  }
}
