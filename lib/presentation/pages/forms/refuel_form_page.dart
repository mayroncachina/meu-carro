import 'package:flutter/material.dart';
import 'package:meus_carros/domain/entities/refuel.dart';
import 'package:meus_carros/domain/repositories/refuel_repository.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class RefuelFormPage extends StatefulWidget {
  final String vehicleId;
  const RefuelFormPage({super.key, required this.vehicleId});

  @override
  State<RefuelFormPage> createState() => _RefuelFormPageState();
}

class _RefuelFormPageState extends State<RefuelFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _dateCtrl = TextEditingController();
  final _kmCtrl = TextEditingController();
  final _litersCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  final _fuelCtrl = TextEditingController(text: 'Gasolina');
  final _stationCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _dateCtrl.dispose();
    _kmCtrl.dispose();
    _litersCtrl.dispose();
    _totalCtrl.dispose();
    _fuelCtrl.dispose();
    _stationCtrl.dispose();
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
      lastDate: DateTime(now.year + 1),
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
      final repo = context.read<RefuelRepository>();
      final r = Refuel(
        id: const Uuid().v4(),
        vehicleId: widget.vehicleId,
        date: DateTime.parse(_dateCtrl.text),
        km: int.parse(_kmCtrl.text),
        liters: double.parse(_litersCtrl.text.replaceAll(',', '.')),
        total: double.parse(_totalCtrl.text.replaceAll(',', '.')),
        fuel: _fuelCtrl.text.trim(),
        station: _stationCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      );
      await repo.add(r);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo abastecimento')),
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
              controller: _litersCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Litros'),
              validator: _req,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _totalCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Valor total (R\$)'),
              validator: _req,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _fuelCtrl,
              decoration: const InputDecoration(labelText: 'Combustível'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stationCtrl,
              decoration: const InputDecoration(labelText: 'Posto'),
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
