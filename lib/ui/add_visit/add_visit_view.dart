import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/visit.dart';
import 'add_visit_view_model.dart';

class AddVisit extends ConsumerStatefulWidget {
  const AddVisit({super.key});
  @override
  ConsumerState<AddVisit> createState() => _AddVisitState();
}

class _AddVisitState extends ConsumerState<AddVisit> {
  final form = GlobalKey<FormState>();
  String shop = '', notes = '';
  Outcome? outcome;

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    final success = await ref
        .read(addVisitProvider.notifier)
        .submit(shop, outcome, notes);
    if (!mounted) return;
    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Couldn’t save locally. Check device storage and retry.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = ref.watch(addVisitProvider).isLoading;
    final vm = ref.read(addVisitProvider.notifier);
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Add new visit')),
        body: SafeArea(
          child: Form(
            key: form,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextFormField(
                  enabled: !saving,
                  decoration: const InputDecoration(labelText: 'Shop name'),
                  textCapitalization: TextCapitalization.words,
                  onChanged: (s) => shop = s,
                  validator: vm.validateShop,
                ),
                const SizedBox(height: 22),
                DropdownButtonFormField<Outcome>(
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Visit outcome'),
                  items: [
                    for (final o in Outcome.values)
                      DropdownMenuItem(value: o, child: Text(o.label)),
                  ],
                  onChanged: saving ? null : (v) => outcome = v,
                  validator: vm.validateOutcome,
                ),
                const SizedBox(height: 22),
                TextFormField(
                  enabled: !saving,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    alignLabelWithHint: true,
                  ),
                  minLines: 5,
                  maxLines: 10,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (s) => notes = s,
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: saving ? null : submit,
                  child: Text(saving ? 'Saving…' : 'Submit visit'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Saved on this device first, even offline.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
