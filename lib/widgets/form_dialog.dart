import 'package:flutter/material.dart';

class FieldDef {
  final String label;
  final bool required;
  final TextInputType keyboard;
  final int maxLines;

  const FieldDef(
    this.label, {
    this.required = false,
    this.keyboard = TextInputType.text,
    this.maxLines = 1,
  });
}

/// Dialog form sederhana. Mengembalikan isi tiap field (urut sesuai [fields]),
/// atau null kalau dibatalkan.
Future<List<String>?> showFormDialog(
  BuildContext context, {
  required String title,
  required List<FieldDef> fields,
  List<String>? initial,
}) {
  return showDialog<List<String>>(
    context: context,
    builder: (_) => _FormDialog(title: title, fields: fields, initial: initial),
  );
}

class _FormDialog extends StatefulWidget {
  final String title;
  final List<FieldDef> fields;
  final List<String>? initial;

  const _FormDialog({required this.title, required this.fields, this.initial});

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.fields.length, (i) {
      final init = widget.initial;
      return TextEditingController(text: (init != null && i < init.length) ? init[i] : '');
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _controllers.map((c) => c.text.trim()).toList());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.fields.length; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextFormField(
                    controller: _controllers[i],
                    keyboardType: widget.fields[i].keyboard,
                    maxLines: widget.fields[i].maxLines,
                    decoration: InputDecoration(
                      labelText: widget.fields[i].label,
                    ),
                    validator: (v) => (widget.fields[i].required && (v == null || v.trim().isEmpty))
                        ? '${widget.fields[i].label} wajib diisi'
                        : null,
                  ),
                ),
            ],
          ),
        ),
      )),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}

Future<bool> konfirmasiHapus(BuildContext context, String nama) async {
  final ya = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus data?'),
      content: Text('"$nama" akan dihapus permanen.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return ya ?? false;
}

void tampilPesan(BuildContext context, String pesan) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
}
