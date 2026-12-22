import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

/// Module 6 – the PDF and Excel files (free packages: pdf, archive,
/// share_plus). Both files are made from the same plain tables, away from
/// the screen's thread so the app stays smooth.
enum CellType { text, whole, money }

typedef ReportColumn = ({String label, CellType type, double width});

class ReportTable {
  const ReportTable(this.title, this.columns, this.rows);
  final String title;
  final List<ReportColumn> columns;

  /// Text, or a number for whole/money columns (a money column may hold
  /// "Rate pending" instead of a number, never 0).
  final List<List<Object>> rows;
}

class ReportFile {
  const ReportFile({
    required this.title,
    required this.subtitle,
    required this.empty,
    required this.page,
    required this.tables,
  });
  final String title, subtitle, empty;

  /// "Page # of ##" – # and ## are filled in for every page.
  final String page;
  final List<ReportTable> tables;
}

final _money = NumberFormat('#,##0.00', 'en');
final _whole = NumberFormat('#,##0', 'en');
String moneyText(num v) => _money.format(v);
String wholeText(num v) => _whole.format(v);

String _cell(Object v, CellType t) => switch (v) {
  num() => t == CellType.money ? moneyText(v) : wholeText(v),
  _ => '$v',
};

/// The PDF's built-in letters have no ₱ and no long dashes.
String pdfText(String s) => s
    .replaceAll('₱', 'PHP ')
    .replaceAll(RegExp('[–—−]'), '-')
    .replaceAll(RegExp('[‘’]'), "'")
    .replaceAll(RegExp('[\u00a0\u202f]'), ' ')
    .replaceAll(RegExp('[^\n\x20-\x7e\u00a1-\u00ff]'), '?');

Future<Uint8List> buildPdf(ReportFile f) {
  const navy = PdfColor.fromInt(0xFF123B5D);
  const muted = PdfColor.fromInt(0xFF526575);
  final doc = pw.Document(title: pdfText(f.title));
  pw.Alignment align(CellType t) =>
      t == CellType.text ? pw.Alignment.centerLeft : pw.Alignment.centerRight;
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(32),
      maxPages: 2000,
      footer: (c) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          pdfText(
            f.page
                .replaceFirst('##', '${c.pagesCount}')
                .replaceFirst('#', '${c.pageNumber}'),
          ),
          style: const pw.TextStyle(fontSize: 8.5, color: muted),
        ),
      ),
      build: (_) => [
        pw.Text(
          pdfText(f.title),
          style: pw.TextStyle(
            fontSize: 17,
            color: navy,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          pdfText(f.subtitle),
          style: const pw.TextStyle(fontSize: 10, color: muted),
        ),
        for (final t in f.tables) ...[
          pw.SizedBox(height: 18),
          pw.Text(
            pdfText(t.title),
            style: pw.TextStyle(
              fontSize: 12,
              color: navy,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          if (t.rows.isEmpty)
            pw.Text(
              pdfText(f.empty),
              style: const pw.TextStyle(fontSize: 9, color: muted),
            )
          else
            pw.TableHelper.fromTextArray(
              headers: [for (final c in t.columns) pdfText(c.label)],
              data: [
                for (final r in t.rows)
                  [
                    for (final (i, v) in r.indexed)
                      pdfText(_cell(v, t.columns[i].type)),
                  ],
              ],
              border: const pw.TableBorder(
                horizontalInside: pw.BorderSide(
                  color: PdfColor.fromInt(0xFFD8E1E8),
                  width: 0.5,
                ),
              ),
              columnWidths: {
                for (final (i, c) in t.columns.indexed)
                  i: pw.FlexColumnWidth(c.width),
              },
              cellAlignments: {
                for (final (i, c) in t.columns.indexed) i: align(c.type),
              },
              headerAlignments: {
                for (final (i, c) in t.columns.indexed) i: align(c.type),
              },
              headerDecoration: const pw.BoxDecoration(color: navy),
              headerStyle: pw.TextStyle(
                fontSize: 8.5,
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 4,
              ),
            ),
        ],
      ],
    ),
  );
  return doc.save();
}

/// A small .xlsx writer: one sheet per table, a bold first row that stays in
/// view, and real numbers so Excel can add them up.
Uint8List buildExcel(ReportFile f) {
  String esc(String s) =>
      const HtmlEscape(HtmlEscapeMode.attribute)
          .convert(s.replaceAll(RegExp('[\x00-\x08\x0b\x0c\x0e-\x1f]'), ''));
  String text(String s, [int style = 0]) =>
      '<c t="inlineStr" s="$style"><is><t xml:space="preserve">${esc(s)}</t></is></c>';
  String cell(Object v, CellType t) => v is num
      ? '<c s="${t == CellType.money ? 3 : 2}"><v>$v</v></c>'
      : text('$v');
  String sheet(int i) {
    final t = f.tables[i];
    final rows = [
      if (i == 0) ...[text(f.title, 4), text(f.subtitle), ''],
      t.columns.map((c) => text(c.label, 1)).join(),
      for (final r in t.rows)
        [for (final (k, v) in r.indexed) cell(v, t.columns[k].type)].join(),
    ];
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        '<sheetViews><sheetView workbookViewId="0">'
        '${i == 0 ? '' : '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'}'
        '</sheetView></sheetViews><cols>'
        '${[for (final (k, c) in t.columns.indexed) '<col min="${k + 1}" max="${k + 1}" width="${c.width}" customWidth="1"/>'].join()}'
        '</cols><sheetData>${rows.map((r) => '<row>$r</row>').join()}</sheetData></worksheet>';
  }

  final n = f.tables.length;
  String name(int i) {
    final s = f.tables[i].title.replaceAll(RegExp(r'[\\/?*\[\]:]'), ' ');
    return esc(s.length > 31 ? s.substring(0, 31) : s);
  }

  const head = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
  const main = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
  const rel =
      'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  const pkg = 'http://schemas.openxmlformats.org/package/2006';
  const type = 'application/vnd.openxmlformats-officedocument.spreadsheetml';
  final files = {
    '[Content_Types].xml':
        '$head<Types xmlns="$pkg/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="$type.sheet.main+xml"/>'
        '<Override PartName="/xl/styles.xml" ContentType="$type.styles+xml"/>'
        '${[for (var i = 1; i <= n; i++) '<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="$type.worksheet+xml"/>'].join()}'
        '</Types>',
    '_rels/.rels':
        '$head<Relationships xmlns="$pkg/relationships"><Relationship Id="rId1" Type="$rel/officeDocument" Target="xl/workbook.xml"/></Relationships>',
    'xl/workbook.xml':
        '$head<workbook xmlns="$main" xmlns:r="$rel"><sheets>'
        '${[for (var i = 0; i < n; i++) '<sheet name="${name(i)}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}'
        '</sheets></workbook>',
    'xl/_rels/workbook.xml.rels':
        '$head<Relationships xmlns="$pkg/relationships">'
        '${[for (var i = 1; i <= n; i++) '<Relationship Id="rId$i" Type="$rel/worksheet" Target="worksheets/sheet$i.xml"/>'].join()}'
        '<Relationship Id="rId${n + 1}" Type="$rel/styles" Target="styles.xml"/></Relationships>',
    // Styles: 0 plain, 1 header, 2 whole number, 3 money, 4 title.
    'xl/styles.xml':
        '$head<styleSheet xmlns="$main">'
        '<fonts count="3"><font><sz val="11"/><name val="Calibri"/></font>'
        '<font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>'
        '<font><b/><sz val="14"/><name val="Calibri"/></font></fonts>'
        '<fills count="3"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill>'
        '<fill><patternFill patternType="solid"><fgColor rgb="FF123B5D"/><bgColor indexed="64"/></patternFill></fill></fills>'
        '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
        '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
        '<cellXfs count="5"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
        '<xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>'
        '<xf numFmtId="3" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        '<xf numFmtId="4" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        '<xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs></styleSheet>',
    for (var i = 0; i < n; i++) 'xl/worksheets/sheet${i + 1}.xml': sheet(i),
  };
  final zip = Archive();
  files.forEach((path, xml) => zip.addFile(ArchiveFile.string(path, xml)));
  return ZipEncoder().encodeBytes(zip);
}

/// Makes the file and opens the phone's share window (Messenger, Gmail,
/// Drive, print…). Tests replace it.
typedef ReportSharer = Future<void> Function(
  ReportFile file,
  String name, {
  required bool pdf,
});

final reportSharerProvider = Provider<ReportSharer>(
  (_) => (file, name, {required pdf}) async {
    final bytes = pdf
        ? await compute(buildPdf, file)
        : await compute(buildExcel, file);
    final fullName = '$name.${pdf ? 'pdf' : 'xlsx'}';
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            bytes,
            name: fullName,
            mimeType: pdf ? 'application/pdf' : 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ),
        ],
        fileNameOverrides: [fullName],
      ),
    );
  },
);
