import 'package:flutter/material.dart';

import 'package:wallet_unsaac/features/auth/domain/rules/display_name_rules.dart';
import 'package:wallet_unsaac/features/auth/presentation/utils/auth_validators.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/auth_form_field.dart';

/// Diálogo para editar el nombre para mostrar.
///
/// Devuelve el nombre normalizado, o `null` si el usuario cancela.
/// Un nombre vacío no se puede enviar: el formulario lo bloquea.
class EditDisplayNameDialog extends StatefulWidget {
  const EditDisplayNameDialog({
    super.key,
    this.initialName = '',
  });

  final String initialName;

  static Future<String?> show(
    BuildContext context, {
    String initialName = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => EditDisplayNameDialog(initialName: initialName),
    );
  }

  @override
  State<EditDisplayNameDialog> createState() => _EditDisplayNameDialogState();
}

class _EditDisplayNameDialogState extends State<EditDisplayNameDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop(DisplayNameRules.normalize(_name.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nombre para mostrar'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Así te verás en la barra de la billetera.'),
            const SizedBox(height: 16),
            AuthFormField(
              fieldKey: const Key('profile_name'),
              controller: _name,
              label: 'Nombre',
              icon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.done,
              validator: AuthValidators.displayName,
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('profile_save'),
          onPressed: _submit,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
