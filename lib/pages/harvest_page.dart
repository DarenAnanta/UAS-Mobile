import 'package:flutter/material.dart';
import '../models/harvest_model.dart';
import '../services/harvest_service.dart';
import 'form_page.dart';
import '../services/pdf_service.dart';

class HarvestPage extends StatefulWidget {
  const HarvestPage({Key? key}) : super(key: key);
  @override
  State<HarvestPage> createState() => _HarvestPageState();
}

class _HarvestPageState extends State<HarvestPage> {
  final HarvestService _service = HarvestService();
  final PdfService _pdfService = PdfService();
  late Future<List<HarvestModel>> _futureHarvests;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() { _futureHarvests = _service.getHarvests(); });
  }

  void _printPdf() async {
    try {
      final data = await _service.getHarvests();
      if (data.isNotEmpty) await _pdfService.createPdf(data);
      else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak ada data')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal cetak')));
    }
  }

  void _deleteData(String id) async { /* ... kode delete sama ... */
    // (Untuk menyingkat, logika delete sama persis seperti sebelumnya)
    // Gunakan logika delete yang lama, hanya UI yang berubah di bawah.
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data?'),
        content: const Text('Data akan dihapus permanen dari server.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await _service.deleteHarvest(id);
      _refreshData();
    }
  }

  // Widget Badge Kualitas (Inovasi UI)
  Widget _buildQualityBadge(String kualitas) {
    Color color = kualitas == 'A' ? Colors.green : (kualitas == 'B' ? Colors.blue : Colors.orange);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color)),
      child: Text("Grade $kualitas", style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100, // Background abu muda
      appBar: AppBar(
        title: const Text('Data Panen Tebu', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.print_rounded, color: Colors.green),
            onPressed: _printPdf,
            style: IconButton.styleFrom(backgroundColor: Colors.green.shade50),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: FutureBuilder<List<HarvestModel>>(
        future: _futureHarvests,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("Belum ada data panen."));

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (ctx, index) {
              final item = snapshot.data![index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        width: 50, height: 50,
                        decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)),
                        child: Center(child: Text(item.rendemen.toStringAsFixed(0), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green.shade800))),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.petani, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text("${item.berat} Ton", style: TextStyle(color: Colors.grey.shade600)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildQualityBadge(item.kualitas),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              InkWell(onTap: () async { if(await Navigator.push(context, MaterialPageRoute(builder: (_) => FormPage(data: item))) == true) _refreshData(); }, child: const Icon(Icons.edit_rounded, size: 20, color: Colors.blue)),
                              const SizedBox(width: 12),
                              InkWell(onTap: () => _deleteData(item.id), child: const Icon(Icons.delete_rounded, size: 20, color: Colors.red)),
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async { if(await Navigator.push(context, MaterialPageRoute(builder: (_) => const FormPage())) == true) _refreshData(); },
        label: const Text('Input Panen'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.green.shade700,
      ),
    );
  }
}