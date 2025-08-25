import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/refuel.dart';
import '../../../domain/repositories/refuel_repository.dart';
import '../../../domain/repositories/vehicle_repository.dart';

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
  int? _currentKm; // KM atual do veículo (para exibir/validar)

  @override
  void initState() {
    super.initState();
    // Carrega o KM atual do veículo para validar/exibir no topo do form
    Future.microtask(() async {
      final vRepo = context.read<VehicleRepository>();
      final v = await vRepo.getById(widget.vehicleId);
      if (mounted) setState(() => _currentKm = v?.currentKm);
    });
  }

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

    // Parse seguro (troca vírgula por ponto para doubles)
    final parsedKm = int.tryParse(_kmCtrl.text);
    final parsedLiters = double.tryParse(_litersCtrl.text.replaceAll(',', '.'));
    final parsedTotal = UtilBrasilFields.converterMoedaParaDouble(
      _totalCtrl.text,
    );

    if (parsedKm == null || parsedKm < 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('KM inválido')));
      return;
    }
    if (parsedLiters == null || parsedLiters <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Litros inválidos')));
      return;
    }
    if (parsedTotal == null || parsedTotal <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Valor total inválido')));
      return;
    }

    // Valida contra o KM atual do veículo (se conhecido)
    final curKm = _currentKm ?? 0;
    if (parsedKm < curKm) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'KM do abastecimento ($parsedKm) não pode ser menor que o KM atual ($curKm)',
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final refuelRepo = context.read<RefuelRepository>();
      final vehicleRepo = context.read<VehicleRepository>();

      // 1) Salva o abastecimento
      final r = Refuel(
        id: const Uuid().v4(),
        vehicleId: widget.vehicleId,
        date: DateTime.parse(_dateCtrl.text),
        km: parsedKm,
        liters: parsedLiters,
        total: parsedTotal,
        fuel: _fuelCtrl.text.trim(),
        station: _stationCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      );
      await refuelRepo.add(r);

      // 2) Se o KM informado > KM atual, atualiza o veículo
      if (parsedKm > curKm) {
        await vehicleRepo.updateKm(widget.vehicleId, parsedKm);
      }

      if (!mounted) return;
      Navigator.of(
        context,
      ).pop(true); // retorna true (telas/VMs já fazem refresh)
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kmInfo = _currentKm == null ? 'carregando…' : '${_currentKm} km';

    return Scaffold(
      appBar: AppBar(title: const Text('Novo abastecimento')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Veículo: #${widget.vehicleId} • KM atual: $kmInfo',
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
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                RealInputFormatter(moeda: true),
              ],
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
