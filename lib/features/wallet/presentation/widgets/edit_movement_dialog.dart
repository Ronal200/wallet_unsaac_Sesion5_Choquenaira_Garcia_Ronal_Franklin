import 'package:flutter/material.dart';

import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Formulario mínimo para editar el título y el monto de un movimiento.
///
/// Solo construye el movimiento editado con copyWith: no calcula saldos ni
/// llama al repositorio. Devuelve null si el usuario cancela.
class EditMovementDialog extends StatefulWidget {
  const EditMovementDialog({
    super.key,
    required this.movement,
  });

  final Movement movement;

  /// Abre el diálogo y devuelve el movimiento editado, o null si se cancela.
  static Future<Movement?> show(BuildContext context, Movement movement) {
    return showDialog<Movement>(
      context: context,
      builder: (_) => EditMovementDialog(movement: movement),
    );
  }

  @override
  State<EditMovementDialog> createState() => _EditMovementDialogState();
}

class _EditMovementDialogState extends State<EditMovementDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.movement.title);
    _amountController = TextEditingController(
      text: widget.movement.amount.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  double? _parseAmount(String? value) {
    return double.tryParse((value ?? '').trim().replaceAll(',', '.'));
  }

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa un título.';
    }
    return null;
  }

  String? _validateAmount(String? value) {
    final amount = _parseAmount(value);

    if (amount == null || amount <= 0) {
      return 'Ingresa un monto mayor que cero.';
    }
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final edited = widget.movement.copyWith(
      title: _titleController.text.trim(),
      amount: _parseAmount(_amountController.text),
    );

    Navigator.pop(context, edited);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar movimiento'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Título'),
                textInputAction: TextInputAction.next,
                validator: _validateTitle,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Monto (S/)'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: _validateAmount,
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
