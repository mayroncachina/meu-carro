import 'package:flutter/material.dart';
import 'package:meus_carros/domain/entities/document.dart';
import 'package:meus_carros/domain/repositories/document_repository.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class DocumentFormPage extends StatefulWidget {
  final String vehicleId;
  const DocumentFormPage({super.key, required this.vehicleId});

  @override
  State<DocumentFormPage> createState() => _DocumentFormPageState();
}

class _DocumentFormPageState extends State<DocumentFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _typeCtrl = TextEditingController(); // CRLV, apólice, nota fiscal…
  final _numberCtrl = TextEditingController();
  final _validityCtrl = TextEditingController(); // data de validade
  final _fileCtrl = TextEditingController(); // placeholder (upload virá depois)
  bool _saving = false;

  @override
  void dispose() {
    _typeCtrl.dispose();
    _numberCtrl.dispose();
    _validityCtrl.dispose();
    _fileCtrl.dispose();
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Obrigatório' : null;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      initialDate: now,
    );
    if (picked != null) {
      _validityCtrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final repo = context.read<DocumentRepository>();
      final d = Doc(
        id: const Uuid().v4(),
        vehicleId: widget.vehicleId,
        type: _typeCtrl.text.trim(),
        number: _numberCtrl.text.trim(),
        validity: DateTime.parse(_validityCtrl.text),
        file: _fileCtrl.text.trim(),
      );
      await repo.add(d);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo documento')),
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
                labelText: 'Tipo (CRLV, apólice, nota…)',
              ),
              validator: _req,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _numberCtrl,
              decoration: const InputDecoration(labelText: 'Número'),
              validator: _req,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _validityCtrl,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(labelText: 'Validade'),
              validator: _req,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _fileCtrl,
              decoration: const InputDecoration(
                labelText: 'Arquivo (placeholder)',
              ),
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
