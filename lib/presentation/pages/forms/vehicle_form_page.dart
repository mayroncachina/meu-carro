import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/vehicle.dart';
import '../../../domain/repositories/vehicle_repository.dart';

class VehicleFormPage extends StatefulWidget {
  const VehicleFormPage({super.key});

  @override
  State<VehicleFormPage> createState() => _VehicleFormPageState();
}

class _VehicleFormPageState extends State<VehicleFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _kmCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();

  final _plateMask = MaskTextInputFormatter(
    // Mercosul (simplificada): AAA-1A23 ou AAA-1234 — aqui focamos no clássico AAA-####.
    mask: 'AAA-####',
    filter: {"A": RegExp(r'[A-Za-z]'), "#": RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _plateCtrl.dispose();
    _kmCtrl.dispose();
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Obrigatório' : null;

  String? _validYear(String? v) {
    if (v == null || v.isEmpty) return 'Obrigatório';
    final n = int.tryParse(v);
    if (n == null || n < 1950 || n > DateTime.now().year + 1) {
      return 'Ano inválido';
    }
    return null;
  }

  String? _validKm(String? v) {
    if (v == null || v.isEmpty) return 'Obrigatório';
    final n = int.tryParse(v);
    if (n == null || n < 0) return 'KM inválido';
    return null;
  }

  String? _validPlate(String? v) {
    if (v == null || v.isEmpty) return 'Obrigatório';
    final plate = v.toUpperCase();
    final re = RegExp(r'^[A-Z]{3}-\d{4}$');
    if (!re.hasMatch(plate)) return 'Placa inválida (ex.: ABC-1234)';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final repo = context.read<VehicleRepository>();
      final id = const Uuid().v4();
      final v = Vehicle(
        id: id,
        name: _nameCtrl.text.trim(),
        brand: _brandCtrl.text.trim(),
        model: _modelCtrl.text.trim(),
        year: int.parse(_yearCtrl.text),
        plate: _plateCtrl.text.toUpperCase(),
        currentKm: int.parse(_kmCtrl.text),
      );
      await repo.add(v);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Veículo salvo')));
      Navigator.of(context).pop(true); // retorna true para recarregar lista
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Falha ao salvar')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo veículo')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Apelido',
                  hintText: 'Ex.: Civic do dia a dia',
                ),
                textInputAction: TextInputAction.next,
                validator: _req,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _brandCtrl,
                decoration: const InputDecoration(labelText: 'Marca'),
                textInputAction: TextInputAction.next,
                validator: _req,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _modelCtrl,
                decoration: const InputDecoration(labelText: 'Modelo'),
                textInputAction: TextInputAction.next,
                validator: _req,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _yearCtrl,
                decoration: const InputDecoration(labelText: 'Ano'),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: _validYear,
              ),
              const SizedBox(height: 12),
              const SizedBox(height: 12),
              TextFormField(
                controller: _kmCtrl,
                decoration: const InputDecoration(labelText: 'KM atual'),
                keyboardType: TextInputType.number,
                validator: _validKm,
              ),
              TextFormField(
                controller: _plateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Placa (ABC-1234)',
                ),
                inputFormatters: [_plateMask],
                textCapitalization: TextCapitalization.characters,
                validator: _validPlate,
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
      ),
    );
  }
}
