import 'package:flutter/material.dart';

import 'package:wallet_unsaac/features/auth/presentation/utils/auth_validators.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/auth_form_field.dart';
///import 'package:wallet_unsaac/features/auth/presentation/pages/login_page.dart';

/// Diálogo que pide el correo para recuperar la contraseña.
///
/// Devuelve el correo escrito, o `null` si el usuario cancela.
class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({
    super.key,
    this.initialEmail = '',
  });

  final String initialEmail;

  static Future<String?> show(
    BuildContext context, {
    String initialEmail = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => ForgotPasswordDialog(initialEmail: initialEmail),
    );
  }

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _email;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop(_email.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Recuperar contraseña'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Escribe tu correo. Si está registrado, te enviaremos '
              'un enlace para restablecer tu contraseña.',
            ),
            const SizedBox(height: 16),
            AuthFormField(
              fieldKey: const Key('forgot_email'),
              controller: _email,
              label: 'Correo electrónico',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              validator: AuthValidators.email,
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
          key: const Key('forgot_submit'),
          onPressed: _submit,
          child: const Text('Enviar enlace'),
        ),
      ],
    );
  }
}
