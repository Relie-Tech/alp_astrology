import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../domain/entities/client.dart';
import '../providers/clients_provider.dart';

/// Screen for creating a new client.
class AddClientPage extends ConsumerStatefulWidget {
  /// Creates [AddClientPage].
  const AddClientPage({super.key});

  @override
  ConsumerState<AddClientPage> createState() => _AddClientPageState();
}

class _AddClientPageState extends ConsumerState<AddClientPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  ClientGender _gender = ClientGender.male;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    await ref.read(clientsProvider.notifier).addClient(
          name: _nameController.text,
          gender: _gender,
        );

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AlpGradientAppBar(title: 'Add Client'),
      body: AlpResponsiveScreen(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: AlpResponsive.pagePadding(context),
            children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Client Name',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter client name';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Gender',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ClientGender.values.map((gender) {
                return ChoiceChip(
                  label: Text(gender.label),
                  selected: _gender == gender,
                  onSelected: (_) => setState(() => _gender = gender),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text('Save', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _cancel,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text('Cancel', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
