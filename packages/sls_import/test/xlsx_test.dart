import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:sls_import/sls_import.dart';
import 'package:test/test.dart';

List<int> zip(Map<String, String> parts) {
  final a = Archive();
  parts.forEach((k, v) => a.addFile(ArchiveFile.bytes(k, utf8.encode(v))));
  return ZipEncoder().encode(a);
}

const _wb = '''<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"
 xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
 <workbookPr date1904="1"/><sheets><sheet name="Data" sheetId="1" r:id="rId7"/></sheets></workbook>''';
const _rels =
    '''<Relationships><Relationship Id="rId7" Target="/xl/worksheets/s.xml"/></Relationships>''';
const _shared =
    '''<sst><si><r><t>اسم </t></r><r><t>المنتج</t></r><rPh><t>x</t></rPh></si><si><t>سعر</t></si></sst>''';
const _styles = '''<styleSheet><numFmts><numFmt numFmtId="164" formatCode="[\$-401]dd/mm/yyyy"/>
 <numFmt numFmtId="165" formatCode="&quot;SAR&quot; 0.00"/></numFmts>
 <cellXfs><xf numFmtId="0"/><xf numFmtId="164"/><xf numFmtId="165"/><xf numFmtId="14"/></cellXfs></styleSheet>''';
const _sheet = '''<worksheet><sheetData>
 <row r="2"><c r="A2" t="s"><v>0</v></c><c r="C2" t="s"><v>1</v></c></row>
 <row r="3"><c r="A3" t="inlineStr"><is><t>قهوة &amp; هيل</t></is></c><c r="B3" s="1"><v>0</v></c>
   <c r="C3" s="2"><v>12.5</v></c><c r="D3" t="b"><v>1</v></c></row>
 <row r="5"><c r="C5"><f>1/3</f><v>0.33333333333333331</v></c><c r="A5" t="str"><v>formula text</v></c></row>
</sheetData></worksheet>''';

void main() {
  test('hand-built workbook: rels, rich text, inline, 1904 dates, gaps', () {
    final bytes = zip({
      'xl/workbook.xml': _wb,
      'xl/_rels/workbook.xml.rels': _rels,
      'xl/sharedStrings.xml': _shared,
      'xl/styles.xml': _styles,
      'xl/worksheets/s.xml': _sheet,
    });
    final r = XlsxImporter().importSync(bytes);
    expect(r.info['sheet'], 'Data');
    expect(r.columns, ['اسم المنتج', 'column_2', 'سعر']);
    expect(r.rows.length, 2);
    final row = r.rows.first.values;
    expect(row['اسم المنتج'], 'قهوة & هيل');
    expect(row['column_2'], '1904-01-01');
    expect(row['سعر'], '12.5');
    expect(r.rows.first.valid, isFalse, reason: 'D3 has a value beyond the header');
    expect(r.rows[1].rowNo, 5);
    expect(r.rows[1].values['سعر'], '0.333333333333333');
  });

  test('workbook written by openpyxl (real generator)', () {
    final bytes = File('test/fixtures/products_openpyxl.xlsx').readAsBytesSync();
    expect(XlsxImporter.sheetNamesOf(bytes), ['المنتجات', 'Sheet2']);
    final r = XlsxImporter().importSync(bytes);
    expect(r.columns, ['اسم المنتج', 'السعر', 'الباركود', 'تاريخ الانتهاء', 'الكمية', 'ملاحظة']);
    final a = r.rows[0].values, b = r.rows[1].values, c = r.rows[2].values;
    expect(a['السعر'], '3.5');
    expect(a['الباركود'], '6281007031233');
    expect(a['تاريخ الانتهاء'], '2027-06-30');
    expect(b['السعر'], '0.3');
    expect(b['الباركود'], '036000291452');
    expect(b['تاريخ الانتهاء'], '2027-01-05T14:30:00');
    expect(c['الباركود'], '');
    expect(c['الكمية'], '3');
    final s2 = XlsxImporter(sheet: 'Sheet2', hasHeader: false).importSync(bytes);
    expect(s2.rows.single.values['column_2'], 'x');
  });

  test('dates and numbers helpers', () {
    expect(excelSerialToIso(45000), '2023-03-15');
    expect(excelSerialToIso(60), '1900-02-28');
    expect(excelSerialToIso(1), '1900-01-01');
    expect(excelSerialToIso(0.5), '12:00:00');
    expect(excelSerialToIso(45000.75), '2023-03-15T18:00:00');
    expect(isDateFormatCode('yyyy-mm-dd'), isTrue);
    expect(isDateFormatCode('"d" 0.00'), isFalse);
    expect(isDateFormatCode('[Red]0.00'), isFalse);
    expect(isDateFormatCode('[h]:mm'), isTrue);
    expect(excelNumberText('6.281007031233E+12'), '6281007031233');
    expect(excelNumberText('2.50'), '2.5');
  });

  test('rejects non-zip and missing workbook', () {
    expect(() => XlsxImporter().importSync([1, 2, 3]), throwsA(isA<ImportException>()));
    expect(
      () => XlsxImporter().importSync(zip({'a.txt': 'x'})),
      throwsA(isA<ImportException>().having((e) => e.code, 'code', 'xlsx.no_workbook')),
    );
  });
}
