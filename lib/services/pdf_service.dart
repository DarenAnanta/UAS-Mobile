import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/harvest_model.dart';
import 'package:intl/intl.dart';

class PdfService {
  // Fungsi utama untuk membuat dan menampilkan PDF
  Future<void> createPdf(List<HarvestModel> data) async {
    final doc = pw.Document();

    // Format mata uang (Simulasi)
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    // Menambahkan halaman ke PDF
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // HEADER LAPORAN
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('SugarCane Manager', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                    pw.Text('Laporan Panen Tebu', style: const pw.TextStyle(fontSize: 18)),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // INFO TANGGAL
              pw.Text('Tanggal Cetak: ${DateFormat('dd MMMM yyyy').format(DateTime.now())}'),
              pw.Text('Total Data: ${data.length} Transaksi'),
              pw.Divider(),
              pw.SizedBox(height: 20),

              // TABEL DATA
              pw.Table.fromTextArray(
                context: context,
                border: pw.TableBorder.all(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.green),
                cellAlignment: pw.Alignment.centerLeft,
                headerAlignment: pw.Alignment.centerLeft,
                headers: <String>['No', 'Nama Petani', 'Berat (Ton)', 'Kualitas', 'Rendemen', 'Est. Harga'],
                data: List<List<dynamic>>.generate(
                  data.length,
                      (index) {
                    final item = data[index];
                    // Simulasi hitung harga: Berat * Rendemen * 10.000 (Harga gula asumsi)
                    final estimasiHarga = item.berat * 1000 * (item.rendemen / 100) * 12000;

                    return <dynamic>[
                      index + 1,
                      item.petani,
                      item.berat.toString(),
                      item.kualitas,
                      '${item.rendemen}%',
                      currency.format(estimasiHarga), // Kolom Inovasi Harga
                    ];
                  },
                ),
              ),

              pw.SizedBox(height: 20),

              // FOOTER (Tanda Tangan)
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text('Mengetahui,'),
                      pw.SizedBox(height: 50),
                      pw.Text('( Manajer Pabrik )', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    // Membuka Preview PDF (Bisa langsung Print/Share)
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
  }
}