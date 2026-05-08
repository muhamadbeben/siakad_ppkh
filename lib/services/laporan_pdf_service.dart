import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/prediksi_model.dart';
import '../models/santri_model.dart';

class LaporanPdfService {
  static Future<void> cetakLaporanPrediksi({
    required List<PrediksiModel> prediksiList,
    required String tahunAjaran,
    required String kelas,
  }) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.poppinsRegular();
    final fontBold = await PdfGoogleFonts.poppinsBold();

    final lulus = prediksiList.where((p) => p.isLulus).length;
    final tidakLulus = prediksiList.length - lulus;
    final persen = prediksiList.isEmpty ? 0.0 : (lulus / prediksiList.length) * 100;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _buildHeader(fontBold),
          pw.SizedBox(height: 12),
          _buildSubHeader(tahunAjaran, kelas, font, fontBold),
          pw.SizedBox(height: 12),
          _buildRingkasan(lulus, tidakLulus, persen, font, fontBold),
          pw.SizedBox(height: 16),
          _buildTabelPrediksi(prediksiList, font, fontBold),
          pw.SizedBox(height: 24),
          _buildFooter(font, fontBold),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  static pw.Widget _buildHeader(pw.Font fontBold) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#1B5E20'),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        children: [
          pw.Text('PONDOK PESANTREN KHOIRUL HUDA',
              style: pw.TextStyle(font: fontBold, fontSize: 15, color: PdfColors.white),
              textAlign: pw.TextAlign.center),
          pw.SizedBox(height: 4),
          pw.Text('LAPORAN PREDIKSI KELULUSAN SANTRI',
              style: pw.TextStyle(font: fontBold, fontSize: 13, color: PdfColor.fromHex('#D4A017')),
              textAlign: pw.TextAlign.center),
          pw.SizedBox(height: 4),
          pw.Text('Implementasi Machine Learning - Algoritma Decision Tree',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.white),
              textAlign: pw.TextAlign.center),
        ],
      ),
    );
  }

  static pw.Widget _buildSubHeader(String tahunAjaran, String kelas, pw.Font font, pw.Font fontBold) {
    final now = DateFormat('d MMMM yyyy').format(DateTime.now());
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Tahun Ajaran: $tahunAjaran', style: pw.TextStyle(font: font, fontSize: 10)),
          pw.Text('Kelas: ${kelas.isEmpty ? "Semua" : kelas}', style: pw.TextStyle(font: font, fontSize: 10)),
          pw.Text('Dicetak: $now', style: pw.TextStyle(font: font, fontSize: 10)),
        ],
      ),
    );
  }

  static pw.Widget _buildRingkasan(int lulus, int tidakLulus, double persen, pw.Font font, pw.Font fontBold) {
    return pw.Row(children: [
      _statBox('Total', '${lulus + tidakLulus}', PdfColor.fromHex('#1B5E20'), font, fontBold),
      pw.SizedBox(width: 8),
      _statBox('Lulus', '$lulus', PdfColors.green800, font, fontBold),
      pw.SizedBox(width: 8),
      _statBox('Tidak Lulus', '$tidakLulus', PdfColors.red800, font, fontBold),
      pw.SizedBox(width: 8),
      _statBox('% Lulus', '${persen.toStringAsFixed(1)}%', PdfColor.fromHex('#D4A017'), font, fontBold),
    ]);
  }

  static pw.Widget _statBox(String label, String value, PdfColor color, pw.Font font, pw.Font fontBold) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(color: color, borderRadius: pw.BorderRadius.circular(8)),
        child: pw.Column(children: [
          pw.Text(value, style: pw.TextStyle(font: fontBold, fontSize: 20, color: PdfColors.white), textAlign: pw.TextAlign.center),
          pw.Text(label, style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.white), textAlign: pw.TextAlign.center),
        ]),
      ),
    );
  }

  static pw.Widget _buildTabelPrediksi(List<PrediksiModel> list, pw.Font font, pw.Font fontBold) {
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF1B5E20)),
        children: ['No', 'Nama Santri', 'Kelas', 'Nilai', 'Hadir%', 'Tahfidz', 'Akhlak', 'Hasil', '%']
            .map((h) => pw.Padding(
                  padding: const pw.EdgeInsets.all(5),
                  child: pw.Text(h, style: pw.TextStyle(font: fontBold, fontSize: 8, color: PdfColors.white), textAlign: pw.TextAlign.center),
                ))
            .toList(),
      ),
    ];

    for (int i = 0; i < list.length; i++) {
      final p = list[i];
      rows.add(pw.TableRow(
        decoration: pw.BoxDecoration(color: i.isEven ? PdfColors.grey50 : PdfColors.white),
        children: [
          _cell('${i + 1}', font),
          _cell(p.santriNama, font),
          _cell(p.kelas, font),
          _cell(p.rataRataNilai.toStringAsFixed(1), font),
          _cell('${p.tingkatKehadiran.toStringAsFixed(0)}%', font),
          _cell(p.nilaiTahfidz.toStringAsFixed(1), font),
          _cell(p.nilaiAkhlak.toStringAsFixed(1), font),
          pw.Padding(
            padding: const pw.EdgeInsets.all(5),
            child: pw.Text(p.isLulus ? 'LULUS' : 'TIDAK',
                style: pw.TextStyle(font: fontBold, fontSize: 8, color: p.isLulus ? PdfColors.green800 : PdfColors.red800),
                textAlign: pw.TextAlign.center),
          ),
          _cell('${(p.probabilitasLulus * 100).toStringAsFixed(0)}%', font),
        ],
      ));
    }

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: rows,
    );
  }

  static pw.Widget _cell(String text, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(text, style: pw.TextStyle(font: font, fontSize: 8), textAlign: pw.TextAlign.center),
    );
  }

  static pw.Widget _buildFooter(pw.Font font, pw.Font fontBold) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('Mengetahui, Kepala Pondok', style: pw.TextStyle(font: fontBold, fontSize: 9)),
          pw.SizedBox(height: 36),
          pw.Text('(____________________)', style: pw.TextStyle(font: font, fontSize: 9)),
        ]),
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
          pw.Text('Khoirul Huda, ${DateFormat("d MMMM yyyy").format(DateTime.now())}', style: pw.TextStyle(font: font, fontSize: 9)),
          pw.Text('Admin / Wali Kelas', style: pw.TextStyle(font: fontBold, fontSize: 9)),
          pw.SizedBox(height: 36),
          pw.Text('(____________________)', style: pw.TextStyle(font: font, fontSize: 9)),
        ]),
      ],
    );
  }

  static Future<void> cetakRekapKelas({
    required List<SantriModel> santriList,
    required Map<String, dynamic> statistik,
    required String tahunAjaran,
  }) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.poppinsRegular();
    final fontBold = await PdfGoogleFonts.poppinsBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildHeader(fontBold),
            pw.SizedBox(height: 16),
            pw.Text('REKAP DATA SANTRI - TAHUN AJARAN $tahunAjaran',
                style: pw.TextStyle(font: fontBold, fontSize: 12)),
            pw.Divider(),
            pw.Text('Total Santri: ${statistik["total"]}', style: pw.TextStyle(font: font, fontSize: 10)),
            pw.Text('Santri Aktif: ${statistik["aktif"]}', style: pw.TextStyle(font: font, fontSize: 10)),
            pw.Text('Lulus: ${statistik["lulus"]}', style: pw.TextStyle(font: font, fontSize: 10)),
            pw.Text('Tidak Lulus: ${statistik["tidak_lulus"]}', style: pw.TextStyle(font: font, fontSize: 10)),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }
}
