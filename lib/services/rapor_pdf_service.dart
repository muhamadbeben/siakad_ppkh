import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/rapor_model.dart';

class RaporPdfService {
  static Future<void> cetakRapor(RaporModel rapor) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.poppinsRegular();
    final fontBold = await PdfGoogleFonts.poppinsBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(fontBold),
              pw.SizedBox(height: 16),
              _buildInfoSantri(rapor, font, fontBold),
              pw.SizedBox(height: 16),
              _buildTabelNilai(rapor, font, fontBold),
              pw.SizedBox(height: 16),
              _buildAbsensi(rapor, font, fontBold),
              pw.SizedBox(height: 16),
              _buildCatatan(rapor, font, fontBold),
              pw.SizedBox(height: 24),
              _buildTandaTangan(rapor, font, fontBold),
            ],
          );
        },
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
          pw.Text(
            'PONDOK PESANTREN KHOIRUL HUDA',
            style: pw.TextStyle(font: fontBold, fontSize: 16, color: PdfColors.white),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'RAPOR SANTRI',
            style: pw.TextStyle(font: fontBold, fontSize: 14, color: PdfColor.fromHex('#D4A017')),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Jl. Pesantren No. 1, Khoirul Huda | Telp: (0xxx) xxx-xxxx',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.white),
            textAlign: pw.TextAlign.center,
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoSantri(RaporModel rapor, pw.Font font, pw.Font fontBold) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('IDENTITAS SANTRI', style: pw.TextStyle(font: fontBold, fontSize: 11)),
          pw.Divider(),
          pw.Row(
            children: [
              _infoRow('Nama', rapor.santriNama, font, fontBold),
              _infoRow('NIS', rapor.nis, font, fontBold),
            ],
          ),
          pw.Row(
            children: [
              _infoRow('Kelas', rapor.kelas, font, fontBold),
              _infoRow('Semester', rapor.semester, font, fontBold),
            ],
          ),
          pw.Row(
            children: [
              _infoRow('Tahun Ajaran', rapor.tahunAjaran, font, fontBold),
              _infoRow('Peringkat', '${rapor.peringkat}', font, fontBold),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _infoRow(String label, String value, pw.Font font, pw.Font fontBold) {
    return pw.Expanded(
      child: pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.RichText(
          text: pw.TextSpan(
            children: [
              pw.TextSpan(
                text: '$label: ',
                style: pw.TextStyle(font: fontBold, fontSize: 9),
              ),
              pw.TextSpan(
                text: value,
                style: pw.TextStyle(font: font, fontSize: 9),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static pw.Widget _buildTabelNilai(RaporModel rapor, pw.Font font, pw.Font fontBold) {
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF1B5E20)),
        children: ['No', 'Mata Pelajaran', 'Nilai Akhir', 'Predikat']
            .map((h) => pw.Padding(
                  padding: const pw.EdgeInsets.all(6),
                  child: pw.Text(h,
                      style: pw.TextStyle(font: fontBold, fontSize: 9, color: PdfColors.white)),
                ))
            .toList(),
      ),
    ];

    int i = 1;
    rapor.nilaiPerMapel.forEach((mapel, nilai) {
      String predikat;
      if (nilai >= 90) predikat = 'A';
      else if (nilai >= 80) predikat = 'B';
      else if (nilai >= 70) predikat = 'C';
      else if (nilai >= 60) predikat = 'D';
      else predikat = 'E';

      rows.add(pw.TableRow(
        decoration: pw.BoxDecoration(
          color: i.isEven ? PdfColors.grey100 : PdfColors.white,
        ),
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.all(5),
            child: pw.Text('$i', style: pw.TextStyle(font: font, fontSize: 9)),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.all(5),
            child: pw.Text(mapel, style: pw.TextStyle(font: font, fontSize: 9)),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.all(5),
            child: pw.Text(nilai.toStringAsFixed(1), style: pw.TextStyle(font: font, fontSize: 9)),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.all(5),
            child: pw.Text(predikat, style: pw.TextStyle(font: fontBold, fontSize: 9)),
          ),
        ],
      ));
      i++;
    });

    // Baris rata-rata
    rows.add(pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFD4A017)),
      children: [
        pw.Container(),
        pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text('RATA-RATA', style: pw.TextStyle(font: fontBold, fontSize: 9)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(rapor.rataRata.toStringAsFixed(1),
              style: pw.TextStyle(font: fontBold, fontSize: 9)),
        ),
        pw.Container(),
      ],
    ));

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: rows,
    );
  }

  static pw.Widget _buildAbsensi(RaporModel rapor, pw.Font font, pw.Font fontBold) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('REKAPITULASI KEHADIRAN', style: pw.TextStyle(font: fontBold, fontSize: 11)),
          pw.Divider(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              _absenItem('Hadir', '${rapor.jumlahHadir}', PdfColor.fromHex('#1B5E20'), font, fontBold),
              _absenItem('Izin', '${rapor.jumlahIzin}', PdfColor.fromHex('#D4A017'), font, fontBold),
              _absenItem('Sakit', '${rapor.jumlahSakit}', PdfColors.blue, font, fontBold),
              _absenItem('Alfa', '${rapor.jumlahAlfa}', PdfColors.red, font, fontBold),
              _absenItem('%Hadir', '${rapor.persentaseKehadiran.toStringAsFixed(1)}%', PdfColors.teal, font, fontBold),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _absenItem(String label, String value, PdfColor color, pw.Font font, pw.Font fontBold) {
    return pw.Column(
      children: [
        pw.Text(value, style: pw.TextStyle(font: fontBold, fontSize: 16, color: color)),
        pw.Text(label, style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey600)),
      ],
    );
  }

  static pw.Widget _buildCatatan(RaporModel rapor, pw.Font font, pw.Font fontBold) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('CATATAN WALI KELAS', style: pw.TextStyle(font: fontBold, fontSize: 11)),
          pw.SizedBox(height: 6),
          pw.Text(rapor.catatan.isEmpty ? '-' : rapor.catatan,
              style: pw.TextStyle(font: font, fontSize: 9)),
        ],
      ),
    );
  }

  static pw.Widget _buildTandaTangan(RaporModel rapor, pw.Font font, pw.Font fontBold) {
    final dateStr = DateFormat('d MMMM yyyy', 'id_ID').format(rapor.diterbitkan);
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          children: [
            pw.Text('Mengetahui', style: pw.TextStyle(font: font, fontSize: 9)),
            pw.Text('Kepala Pondok', style: pw.TextStyle(font: fontBold, fontSize: 9)),
            pw.SizedBox(height: 40),
            pw.Text('(_______________)', style: pw.TextStyle(font: font, fontSize: 9)),
          ],
        ),
        pw.Column(
          children: [
            pw.Text('Diterbitkan di Khoirul Huda', style: pw.TextStyle(font: font, fontSize: 9)),
            pw.Text(dateStr, style: pw.TextStyle(font: font, fontSize: 9)),
            pw.SizedBox(height: 8),
            pw.Text('Wali Kelas', style: pw.TextStyle(font: fontBold, fontSize: 9)),
            pw.SizedBox(height: 32),
            pw.Text('(${rapor.guruWaliKelas})', style: pw.TextStyle(font: font, fontSize: 9)),
          ],
        ),
        pw.Column(
          children: [
            pw.Text('Orang Tua / Wali', style: pw.TextStyle(font: font, fontSize: 9)),
            pw.SizedBox(height: 40),
            pw.Text('(_______________)', style: pw.TextStyle(font: font, fontSize: 9)),
          ],
        ),
      ],
    );
  }
}
