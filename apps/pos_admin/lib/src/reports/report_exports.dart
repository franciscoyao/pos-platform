import 'dart:convert';
import 'dart:typed_data';

import 'package:pos_core/pos_core.dart';

String reportPaymentMethodLabel(String method) {
  switch (method) {
    case 'cash':
      return 'Dinheiro';
    case 'card':
      return 'Cartão';
    case 'mb_way':
      return 'MB Way';
    default:
      return method;
  }
}

String reportScopeLabel(Map<String, dynamic> report) {
  final restaurantId = jsonString(report, 'restaurant_id');
  if (restaurantId.isEmpty) return 'Todos os restaurantes';
  for (final row in jsonMapList(report['by_restaurant'])) {
    if (jsonString(row, 'restaurant_id') == restaurantId) {
      return jsonString(row, 'restaurant_name');
    }
  }
  return restaurantId;
}

String salesReportFilename(Map<String, dynamic> report, String extension) {
  final from = jsonString(report, 'from', 'inicio');
  final to = jsonString(report, 'to', 'fim');
  return 'relatorio-vendas_${from}_$to.$extension';
}

List<int> buildSalesReportCsvBytes(Map<String, dynamic> report) {
  final csv = buildSalesReportCsv(report);
  return utf8.encode('\uFEFF$csv');
}

String buildSalesReportCsv(Map<String, dynamic> report) {
  final rows = _reportRows(report);
  return rows.map(_csvRow).join('\r\n');
}

List<int> buildSalesReportXlsxBytes(Map<String, dynamic> report) {
  final sheets = _reportSheets(report);
  final files = <_ZipEntry>[];
  final sheetOverrides = StringBuffer();
  final workbookSheets = StringBuffer();
  final workbookRels = StringBuffer();

  for (var i = 0; i < sheets.length; i++) {
    final index = i + 1;
    final sheet = sheets[i];
    files.add(_ZipEntry(
      'xl/worksheets/sheet$index.xml',
      utf8.encode(_sheetXml(sheet.rows)),
    ));
    sheetOverrides.writeln(
      '<Override PartName="/xl/worksheets/sheet$index.xml" '
      'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>',
    );
    workbookSheets.writeln(
      '<sheet name="${_xmlEscape(sheet.name)}" sheetId="$index" r:id="rId$index"/>',
    );
    workbookRels.writeln(
      '<Relationship Id="rId$index" '
      'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" '
      'Target="worksheets/sheet$index.xml"/>',
    );
  }

  files.add(_ZipEntry(
    '[Content_Types].xml',
    utf8.encode(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/xl/workbook.xml" '
      'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
      '$sheetOverrides'
      '</Types>',
    ),
  ));
  files.add(_ZipEntry(
    '_rels/.rels',
    utf8.encode(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" '
      'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" '
      'Target="xl/workbook.xml"/>'
      '</Relationships>',
    ),
  ));
  files.add(_ZipEntry(
    'xl/workbook.xml',
    utf8.encode(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
      '<sheets>$workbookSheets</sheets>'
      '</workbook>',
    ),
  ));
  files.add(_ZipEntry(
    'xl/_rels/workbook.xml.rels',
    utf8.encode(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '$workbookRels'
      '</Relationships>',
    ),
  ));

  return _storedZip(files);
}

List<List<Object?>> _reportRows(Map<String, dynamic> report) {
  final rows = <List<Object?>>[];
  void blank() {
    if (rows.isNotEmpty && rows.last.isNotEmpty) rows.add(<Object?>[]);
  }

  void section(String title, List<Object?> header, List<List<Object?>> body) {
    blank();
    rows.add([title]);
    rows.add(header);
    rows.addAll(body);
  }

  final summary = jsonMap(report['summary']);
  final daily = jsonMapList(report['daily']);
  final restaurants = jsonMapList(report['by_restaurant']);
  final methods = jsonMapList(report['by_payment_method']);
  final vat = jsonMapList(report['vat_breakdown']);
  final shifts = jsonMapList(report['shifts']);

  rows.add(['Relatório de vendas']);
  rows.add(['Restaurante', reportScopeLabel(report)]);
  rows.add(['De', jsonString(report, 'from')]);
  rows.add(['Até', jsonString(report, 'to')]);
  rows.add(['Fuso horário', jsonString(report, 'timezone')]);
  rows.add(['Moeda', jsonString(report, 'currency')]);
  rows.add(['Gerado em', jsonString(report, 'generated_at')]);

  section('Resumo', ['Métrica', 'Valor'], [
    ['Vendas brutas', _money(summary, 'gross_sales_cents')],
    ['Descontos', _money(summary, 'discount_cents')],
    ['Vendas líquidas', _money(summary, 'net_sales_cents')],
    ['IVA', _money(summary, 'vat_cents')],
    ['Pagamentos', _money(summary, 'payments_cents')],
    ['Reembolsos', _money(summary, 'refunds_cents')],
    ['Recebido líquido', _money(summary, 'net_received_cents')],
    ['Contas pagas', jsonInt(summary, 'paid_bills')],
    ['Ticket médio', _money(summary, 'average_ticket_cents')],
  ]);

  section('Diário', [
    'Data',
    'Vendas brutas',
    'Descontos',
    'Vendas líquidas',
    'IVA',
    'Pagamentos',
    'Reembolsos',
    'Recebido líquido',
    'Contas pagas',
  ], [
    for (final row in daily)
      [
        jsonString(row, 'date'),
        _money(row, 'gross_sales_cents'),
        _money(row, 'discount_cents'),
        _money(row, 'net_sales_cents'),
        _money(row, 'vat_cents'),
        _money(row, 'payments_cents'),
        _money(row, 'refunds_cents'),
        _money(row, 'net_received_cents'),
        jsonInt(row, 'paid_bills'),
      ],
  ]);

  section('Restaurantes', [
    'Restaurante',
    'Fuso horário',
    'Vendas brutas',
    'Descontos',
    'Vendas líquidas',
    'IVA',
    'Pagamentos',
    'Reembolsos',
    'Recebido líquido',
    'Contas pagas',
    'Ticket médio',
  ], [
    for (final row in restaurants)
      [
        jsonString(row, 'restaurant_name'),
        jsonString(row, 'timezone'),
        _money(row, 'gross_sales_cents'),
        _money(row, 'discount_cents'),
        _money(row, 'net_sales_cents'),
        _money(row, 'vat_cents'),
        _money(row, 'payments_cents'),
        _money(row, 'refunds_cents'),
        _money(row, 'net_received_cents'),
        jsonInt(row, 'paid_bills'),
        _money(row, 'average_ticket_cents'),
      ],
  ]);

  section('Pagamentos', ['Método', 'Pagamentos', 'Reembolsos', 'Líquido'], [
    for (final row in methods)
      [
        reportPaymentMethodLabel(jsonString(row, 'method')),
        _money(row, 'payments_cents'),
        _money(row, 'refunds_cents'),
        _money(row, 'net_cents'),
      ],
  ]);

  section('IVA', ['Taxa IVA (bps)', 'Base bruta', 'IVA', 'Líquido'], [
    for (final row in vat)
      [
        jsonInt(row, 'rate_bps'),
        _money(row, 'gross_cents'),
        _money(row, 'vat_cents'),
        _money(row, 'net_cents'),
      ],
  ]);

  section('Turnos', [
    'Turno',
    'Restaurante',
    'Estado',
    'Aberto por',
    'Aberto em',
    'Fechado por',
    'Fechado em',
    'Fundo inicial',
    'Vendas em dinheiro',
    'Reembolsos em dinheiro',
    'Entradas',
    'Saídas',
    'Fecho esperado',
    'Fecho registado',
    'Contado',
    'Diferença',
    'Notas',
  ], [
    for (final row in shifts)
      [
        jsonString(row, 'id'),
        jsonString(row, 'restaurant_name'),
        jsonString(row, 'status'),
        jsonString(row, 'opened_by_name'),
        jsonString(row, 'opened_at'),
        jsonString(row, 'closed_by_name'),
        jsonString(row, 'closed_at'),
        _money(row, 'opening_float_cents'),
        _money(row, 'cash_sales_cents'),
        _money(row, 'cash_refunds_cents'),
        _money(row, 'pay_in_cents'),
        _money(row, 'pay_out_cents'),
        _money(row, 'expected_closing_cents'),
        _optionalMoney(row, 'recorded_expected_closing_cents'),
        _optionalMoney(row, 'counted_closing_cents'),
        _optionalMoney(row, 'difference_cents'),
        jsonString(row, 'notes'),
      ],
  ]);

  return rows;
}

String _money(Map<String, dynamic> row, String key) =>
    formatCentsPlain(jsonInt(row, key));

String _optionalMoney(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value == null) return '';
  if (value is num) return formatCentsPlain(value);
  if (value is String) return value;
  return '';
}

String _csvRow(List<Object?> row) => row.map(_csvCell).join(',');

String _csvCell(Object? cell) {
  if (cell == null) return '';
  final text = cell.toString();
  if (text.contains(',') || text.contains('"') || text.contains('\n') || text.contains('\r')) {
    return '"${text.replaceAll('"', '""')}"';
  }
  return text;
}

class _ReportSheet {
  const _ReportSheet(this.name, this.rows);
  final String name;
  final List<List<Object?>> rows;
}

List<_ReportSheet> _reportSheets(Map<String, dynamic> report) {
  final summary = jsonMap(report['summary']);
  final daily = jsonMapList(report['daily']);
  final restaurants = jsonMapList(report['by_restaurant']);
  final methods = jsonMapList(report['by_payment_method']);
  final vat = jsonMapList(report['vat_breakdown']);
  final shifts = jsonMapList(report['shifts']);

  return [
    _ReportSheet('Resumo', [
      ['Relatório de vendas'],
      ['Restaurante', reportScopeLabel(report)],
      ['De', jsonString(report, 'from')],
      ['Até', jsonString(report, 'to')],
      ['Fuso horário', jsonString(report, 'timezone')],
      ['Moeda', jsonString(report, 'currency')],
      ['Gerado em', jsonString(report, 'generated_at')],
      <Object?>[],
      ['Métrica', 'Valor'],
      ['Vendas brutas', _moneyValue(summary, 'gross_sales_cents')],
      ['Descontos', _moneyValue(summary, 'discount_cents')],
      ['Vendas líquidas', _moneyValue(summary, 'net_sales_cents')],
      ['IVA', _moneyValue(summary, 'vat_cents')],
      ['Pagamentos', _moneyValue(summary, 'payments_cents')],
      ['Reembolsos', _moneyValue(summary, 'refunds_cents')],
      ['Recebido líquido', _moneyValue(summary, 'net_received_cents')],
      ['Contas pagas', jsonInt(summary, 'paid_bills')],
      ['Ticket médio', _moneyValue(summary, 'average_ticket_cents')],
    ]),
    _ReportSheet('Diário', [
      [
        'Data',
        'Vendas brutas',
        'Descontos',
        'Vendas líquidas',
        'IVA',
        'Pagamentos',
        'Reembolsos',
        'Recebido líquido',
        'Contas pagas',
      ],
      for (final row in daily)
        [
          jsonString(row, 'date'),
          _moneyValue(row, 'gross_sales_cents'),
          _moneyValue(row, 'discount_cents'),
          _moneyValue(row, 'net_sales_cents'),
          _moneyValue(row, 'vat_cents'),
          _moneyValue(row, 'payments_cents'),
          _moneyValue(row, 'refunds_cents'),
          _moneyValue(row, 'net_received_cents'),
          jsonInt(row, 'paid_bills'),
        ],
    ]),
    _ReportSheet('Restaurantes', [
      [
        'Restaurante',
        'Fuso horário',
        'Vendas brutas',
        'Descontos',
        'Vendas líquidas',
        'IVA',
        'Pagamentos',
        'Reembolsos',
        'Recebido líquido',
        'Contas pagas',
        'Ticket médio',
      ],
      for (final row in restaurants)
        [
          jsonString(row, 'restaurant_name'),
          jsonString(row, 'timezone'),
          _moneyValue(row, 'gross_sales_cents'),
          _moneyValue(row, 'discount_cents'),
          _moneyValue(row, 'net_sales_cents'),
          _moneyValue(row, 'vat_cents'),
          _moneyValue(row, 'payments_cents'),
          _moneyValue(row, 'refunds_cents'),
          _moneyValue(row, 'net_received_cents'),
          jsonInt(row, 'paid_bills'),
          _moneyValue(row, 'average_ticket_cents'),
        ],
    ]),
    _ReportSheet('Pagamentos', [
      ['Método', 'Pagamentos', 'Reembolsos', 'Líquido'],
      for (final row in methods)
        [
          reportPaymentMethodLabel(jsonString(row, 'method')),
          _moneyValue(row, 'payments_cents'),
          _moneyValue(row, 'refunds_cents'),
          _moneyValue(row, 'net_cents'),
        ],
    ]),
    _ReportSheet('IVA', [
      ['Taxa IVA (bps)', 'Base bruta', 'IVA', 'Líquido'],
      for (final row in vat)
        [
          jsonInt(row, 'rate_bps'),
          _moneyValue(row, 'gross_cents'),
          _moneyValue(row, 'vat_cents'),
          _moneyValue(row, 'net_cents'),
        ],
    ]),
    _ReportSheet('Turnos', [
      [
        'Turno',
        'Restaurante',
        'Estado',
        'Aberto por',
        'Aberto em',
        'Fechado por',
        'Fechado em',
        'Fundo inicial',
        'Vendas em dinheiro',
        'Reembolsos em dinheiro',
        'Entradas',
        'Saídas',
        'Fecho esperado',
        'Fecho registado',
        'Contado',
        'Diferença',
        'Notas',
      ],
      for (final row in shifts)
        [
          jsonString(row, 'id'),
          jsonString(row, 'restaurant_name'),
          jsonString(row, 'status'),
          jsonString(row, 'opened_by_name'),
          jsonString(row, 'opened_at'),
          jsonString(row, 'closed_by_name'),
          jsonString(row, 'closed_at'),
          _moneyValue(row, 'opening_float_cents'),
          _moneyValue(row, 'cash_sales_cents'),
          _moneyValue(row, 'cash_refunds_cents'),
          _moneyValue(row, 'pay_in_cents'),
          _moneyValue(row, 'pay_out_cents'),
          _moneyValue(row, 'expected_closing_cents'),
          _optionalMoneyValue(row, 'recorded_expected_closing_cents'),
          _optionalMoneyValue(row, 'counted_closing_cents'),
          _optionalMoneyValue(row, 'difference_cents'),
          jsonString(row, 'notes'),
        ],
    ]),
  ];
}

num _moneyValue(Map<String, dynamic> row, String key) =>
    double.tryParse(formatCentsPlain(jsonInt(row, key))) ?? 0;

num? _optionalMoneyValue(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value is num) return double.tryParse(formatCentsPlain(value)) ?? 0;
  return null;
}

String _sheetXml(List<List<Object?>> rows) {
  final buffer = StringBuffer()
    ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
    ..write('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">')
    ..write('<sheetData>');
  for (var r = 0; r < rows.length; r++) {
    final rowNumber = r + 1;
    final row = rows[r];
    buffer.write('<row r="$rowNumber">');
    for (var c = 0; c < row.length; c++) {
      final value = row[c];
      if (value == null) continue;
      final ref = '${_columnName(c)}$rowNumber';
      if (value is num) {
        buffer.write('<c r="$ref" t="n"><v>$value</v></c>');
      } else {
        final text = value.toString();
        if (text.isEmpty) continue;
        buffer.write(
          '<c r="$ref" t="inlineStr"><is><t xml:space="preserve">${_xmlEscape(text)}</t></is></c>',
        );
      }
    }
    buffer.write('</row>');
  }
  buffer.write('</sheetData></worksheet>');
  return buffer.toString();
}

String _columnName(int index) {
  var n = index + 1;
  final chars = <int>[];
  while (n > 0) {
    final rem = (n - 1) % 26;
    chars.insert(0, 65 + rem);
    n = (n - 1) ~/ 26;
  }
  return String.fromCharCodes(chars);
}

String _xmlEscape(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;');

class _ZipEntry {
  const _ZipEntry(this.name, this.data);
  final String name;
  final List<int> data;
}

List<int> _storedZip(List<_ZipEntry> entries) {
  final out = BytesBuilder(copy: false);
  final central = BytesBuilder(copy: false);
  const dosTime = 0;
  const dosDate = (46 << 9) | (1 << 5) | 1; // 2026-01-01

  for (final entry in entries) {
    final name = utf8.encode(entry.name);
    final data = entry.data;
    final crc = _crc32(data);
    final offset = out.length;

    out.add(_le32(0x04034b50));
    out.add(_le16(20));
    out.add(_le16(0x0800));
    out.add(_le16(0));
    out.add(_le16(dosTime));
    out.add(_le16(dosDate));
    out.add(_le32(crc));
    out.add(_le32(data.length));
    out.add(_le32(data.length));
    out.add(_le16(name.length));
    out.add(_le16(0));
    out.add(name);
    out.add(data);

    central.add(_le32(0x02014b50));
    central.add(_le16(20));
    central.add(_le16(20));
    central.add(_le16(0x0800));
    central.add(_le16(0));
    central.add(_le16(dosTime));
    central.add(_le16(dosDate));
    central.add(_le32(crc));
    central.add(_le32(data.length));
    central.add(_le32(data.length));
    central.add(_le16(name.length));
    central.add(_le16(0));
    central.add(_le16(0));
    central.add(_le16(0));
    central.add(_le16(0));
    central.add(_le32(0));
    central.add(_le32(offset));
    central.add(name);
  }

  final centralBytes = central.toBytes();
  final centralOffset = out.length;
  out.add(centralBytes);
  out.add(_le32(0x06054b50));
  out.add(_le16(0));
  out.add(_le16(0));
  out.add(_le16(entries.length));
  out.add(_le16(entries.length));
  out.add(_le32(centralBytes.length));
  out.add(_le32(centralOffset));
  out.add(_le16(0));
  return out.toBytes();
}

List<int> _le16(int value) => [value & 0xff, (value >> 8) & 0xff];

List<int> _le32(int value) => [
  value & 0xff,
  (value >> 8) & 0xff,
  (value >> 16) & 0xff,
  (value >> 24) & 0xff,
];

int _crc32(List<int> data) {
  final table = _crcTable;
  var crc = 0xFFFFFFFF;
  for (final byte in data) {
    crc = table[(crc ^ byte) & 0xff] ^ (crc >> 8);
  }
  return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});
