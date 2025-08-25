import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:meus_carros/domain/entities/expense.dart';
import 'package:meus_carros/domain/repositories/expense_repository.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class ExpenseFormPage extends StatefulWidget {
  final String vehicleId;
  const ExpenseFormPage({super.key, required this.vehicleId});

  @override
  State<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends State<ExpenseFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _categoryCtrl = TextEditingController(); // IPVA/seguro/multa/outros
  final _dateCtrl = TextEditingController();
  final _valueCtrl = TextEditingController();
  final _statusCtrl = TextEditingController(text: 'Pago'); // Pago | Em aberto
  final _notesCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _categoryCtrl.dispose();
    _dateCtrl.dispose();
    _valueCtrl.dispose();
    _statusCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Obrigatório' : null;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 2),
      initialDate: now,
    );
    if (picked != null) {
      _dateCtrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final repo = context.read<ExpenseRepository>();
      final e = Expense(
        id: const Uuid().v4(),
        vehicleId: widget.vehicleId,
        category: _categoryCtrl.text.trim(),
        date: DateTime.parse(_dateCtrl.text),
        value: UtilBrasilFields.converterMoedaParaDouble(_valueCtrl.text),
        status: _statusCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      );
      await repo.add(e);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova despesa')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Veículo: #${widget.vehicleId}',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _categoryCtrl,
              decoration: const InputDecoration(
                labelText: 'Categoria (IPVA, seguro, multa, outros)',
              ),
              validator: _req,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dateCtrl,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(labelText: 'Data'),
              validator: _req,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _valueCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                RealInputFormatter(moeda: true),
              ],
              decoration: const InputDecoration(labelText: 'Valor (R\$)'),
              validator: _req,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _statusCtrl,
              decoration: const InputDecoration(
                labelText: 'Status (Pago / Em aberto)',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Notas'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon:
                  _saving
                      ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Icon(Icons.check),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
