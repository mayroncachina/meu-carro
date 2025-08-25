import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:meus_carros/domain/entities/maintenance.dart';
import 'package:meus_carros/domain/repositories/maintenance_repository.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class MaintenanceFormPage extends StatefulWidget {
  final String vehicleId;
  const MaintenanceFormPage({super.key, required this.vehicleId});

  @override
  State<MaintenanceFormPage> createState() => _MaintenanceFormPageState();
}

class _MaintenanceFormPageState extends State<MaintenanceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _typeCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _kmCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  final _shopCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _typeCtrl.dispose();
    _dateCtrl.dispose();
    _kmCtrl.dispose();
    _costCtrl.dispose();
    _shopCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Obrigatório' : null;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 1),
      initialDate: now,
    );
    if (picked != null)
      _dateCtrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final repo = context.read<MaintenanceRepository>();
      final m = Maintenance(
        id: const Uuid().v4(),
        vehicleId: widget.vehicleId,
        type: _typeCtrl.text.trim(),
        date: DateTime.parse(_dateCtrl.text),
        km: int.parse(_kmCtrl.text),
        cost: UtilBrasilFields.converterMoedaParaDouble(_costCtrl.text),
        shop: _shopCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      );
      await repo.add(m);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova manutenção')),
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
              controller: _typeCtrl,
              decoration: const InputDecoration(
                labelText: 'Tipo (ex.: troca de óleo)',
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
              controller: _kmCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'KM'),
              validator: _req,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _costCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                RealInputFormatter(moeda: true), // 1.234,56
              ],
              decoration: const InputDecoration(labelText: 'Custo (R\$)'),
              validator: _req,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _shopCtrl,
              decoration: const InputDecoration(labelText: 'Oficina'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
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
