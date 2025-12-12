import 'package:flutter/material.dart';
import '../models/harvest_model.dart';
import '../services/harvest_service.dart';

class FormPage extends StatefulWidget {
  final HarvestModel? data; // Jika null = Tambah Baru, Jika ada = Edit

  const FormPage({Key? key, this.data}) : super(key: key);

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final _petaniController = TextEditingController();
  final _beratController = TextEditingController();
  String _selectedKualitas = 'A';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.data != null) {
      _petaniController.text = widget.data!.petani;
      _beratController.text = widget.data!.berat.toString();
      const List<String> opsiValid = ['A', 'B', 'C'];

      if (opsiValid.contains(widget.data!.kualitas)) {
        // Jika cocok (misal 'A'), pakai data itu
        _selectedKualitas = widget.data!.kualitas;
      } else {
        // Jika data aneh (misal 'kualitas 2'), paksa jadi default 'A'
        _selectedKualitas = 'A';
      }
      // -------------------------
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Logika Kalkulasi Rendemen (Pengganti Kalkulator Lama)
      double berat = double.parse(_beratController.text);
      double rendemen = 10.0;
      if (_selectedKualitas == 'B') rendemen = 8.0;
      if (_selectedKualitas == 'C') rendemen = 6.0;

      final newData = HarvestModel(
        id: widget.data?.id ?? '',
        petani: _petaniController.text,
        berat: berat,
        kualitas: _selectedKualitas,
        rendemen: rendemen,
      );

      final service = HarvestService();
      bool success;

      if (widget.data == null) {
        success = await service.addHarvest(newData); // Create
      } else {
        success = await service.updateHarvest(widget.data!.id, newData); // Update
      }

      setState(() => _isLoading = false);

      if (success && mounted) {
        Navigator.pop(context, true); // Sukses, kembali
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan data')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.data == null ? 'Tambah Panen' : 'Edit Panen')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _petaniController,
                decoration: const InputDecoration(labelText: 'Nama Petani'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _beratController,
                decoration: const InputDecoration(labelText: 'Berat Tebu (Ton)'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedKualitas,
                items: ['A', 'B', 'C'].map((e) => DropdownMenuItem(value: e, child: Text("Kualitas $e"))).toList(),
                onChanged: (v) => setState(() => _selectedKualitas = v!),
                decoration: const InputDecoration(labelText: 'Kualitas'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('SIMPAN DATA'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}