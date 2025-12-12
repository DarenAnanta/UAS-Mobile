import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Wajib import intl
import '../models/plant_model.dart';
import '../services/plant_service.dart';

class PlantPage extends StatefulWidget {
  const PlantPage({Key? key}) : super(key: key);

  @override
  State<PlantPage> createState() => _PlantPageState();
}

class _PlantPageState extends State<PlantPage> {
  final PlantService _service = PlantService();
  late Future<List<PlantModel>> _futurePlants;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _futurePlants = _service.getPlants();
    });
  }

  // Form Tambah Data (Modal Bottom Sheet)
  void _showAddForm() {
    final _blokCtrl = TextEditingController();
    final _varietasCtrl = TextEditingController();
    final _luasCtrl = TextEditingController();
    DateTime _selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Tanam Baru", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                TextField(controller: _blokCtrl, decoration: const InputDecoration(labelText: 'Nama Blok Lahan')),
                TextField(controller: _varietasCtrl, decoration: const InputDecoration(labelText: 'Varietas Tebu (Misal: BZ 132)')),
                TextField(controller: _luasCtrl, decoration: const InputDecoration(labelText: 'Luas Lahan (Ha)'), keyboardType: TextInputType.number),
                const SizedBox(height: 15),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.green),
                    const SizedBox(width: 10),
                    Text("Tgl Tanam: ${DateFormat('dd MMM yyyy').format(_selectedDate)}"),
                    const Spacer(),
                    TextButton(
                      child: const Text("Pilih Tanggal"),
                      onPressed: () async {
                        final picked = await showDatePicker(
                            context: context, initialDate: _selectedDate, firstDate: DateTime(2020), lastDate: DateTime.now());
                        if (picked != null) setModalState(() => _selectedDate = picked);
                      },
                    )
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text("SIMPAN DATA", style: TextStyle(color: Colors.white)),
                    onPressed: () async {
                      if (_blokCtrl.text.isEmpty || _luasCtrl.text.isEmpty) return;
                      final newPlant = PlantModel(
                        id: '', blok: _blokCtrl.text, varietas: _varietasCtrl.text,
                        luas: double.parse(_luasCtrl.text), tanggalTanam: _selectedDate,
                      );
                      await _service.addPlant(newPlant);
                      Navigator.pop(context);
                      _refreshData();
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  void _delete(String id) async {
    await _service.deletePlant(id);
    _refreshData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Monitoring Kebun")),
      body: FutureBuilder<List<PlantModel>>(
        future: _futurePlants,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("Belum ada data tanaman."));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (ctx, index) {
              final item = snapshot.data![index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item.blok, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _delete(item.id))
                        ],
                      ),
                      Text("Varietas: ${item.varietas} | Luas: ${item.luas} Ha"),
                      const SizedBox(height: 10),

                      // INDIKATOR UMUR (LOGIKA CERDAS)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Umur: ${item.umurBulan} Bulan"),
                          Text("Panen: ${DateFormat('MMM yyyy').format(item.estimasiPanen)}",
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // PROGRESS BAR UMUR
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: item.progress,
                          minHeight: 10,
                          backgroundColor: Colors.grey.shade200,
                          color: item.progress >= 1.0 ? Colors.red : Colors.green, // Merah jika sudah waktunya panen
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(item.progress >= 1.0 ? "SIAP PANEN!" : "Masa Pertumbuhan",
                          style: TextStyle(fontSize: 12, color: item.progress >= 1.0 ? Colors.red : Colors.grey)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddForm,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add_location_alt),
      ),
    );
  }
}