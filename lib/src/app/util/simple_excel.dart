import 'package:excel_plus/excel_plus.dart';
import 'package:flutter/material.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';

class TColumn<T> {
  TColumn({
    required this.title,
    required this.builder,
    this.numeric = false,
  });

  final String title;
  final bool numeric;
  final Object? Function(T data, int index) builder;
}

ExcelColor _toExcelColor(Color color) {
  final hex = color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
  return ExcelColor.fromHexString('#$hex');
}

CellValue _toCellValue(dynamic value, {required bool numeric}) {
  if (value is num) {
    return DoubleCellValue(value.toDouble());
  }
  if (value is String) {
    if (numeric) {
      final parsed = double.tryParse(value);
      if (parsed != null) return DoubleCellValue(parsed);
    }
    return TextCellValue(value);
  }
  if (value is DateTime) {
    return DateTimeCellValue.fromDateTime(value);
  }
  if (value is bool) {
    return BoolCellValue(value);
  }
  if (value == null) {
    return TextCellValue('');
  }
  return TextCellValue(value.toString());
}

List<int> simpleExcel<T>({
  required BuildContext context,
  required List<T> data,
  required List<TColumn<T>> columns,
}) {
  final theme = Theme.of(context);
  final primaryColor = theme.colorScheme.primary;

  final excel = Excel.createExcel();
  final sheet = excel['Sheet1'];
  final defaultSheet = excel.getDefaultSheet();
  if (defaultSheet != null && defaultSheet != 'Sheet1') {
    excel.delete(defaultSheet);
  }

  final headerBg = _toExcelColor(primaryColor);
  final evenBg = _toExcelColor(primaryColor.lighten(.25));
  final oddBg = _toExcelColor(primaryColor.lighten(.3));

  for (var col = 0; col < columns.length; col++) {
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
      ..value = TextCellValue(columns[col].title)
      ..cellStyle = CellStyle(
        backgroundColorHex: headerBg,
        fontColorHex: ExcelColor.white,
        bold: true,
        fontSize: 14,
        horizontalAlign:
            columns[col].numeric ? HorizontalAlign.Right : HorizontalAlign.Left,
      );
  }

  for (var row = 0; row < data.length; row++) {
    final item = data[row];
    final rowBg = (row + 2).isEven ? evenBg : oddBg;

    for (var col = 0; col < columns.length; col++) {
      final column = columns[col];
      final dynamic value = column.builder(item, row);

      sheet
          .cell(
            CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row + 1),
          )
        ..value = _toCellValue(value, numeric: column.numeric)
        ..cellStyle = CellStyle(
          backgroundColorHex: rowBg,
          numberFormat: value is DateTime
              ? NumFormat.defaultDateTime
              : NumFormat.standard_0,
          horizontalAlign:
              column.numeric ? HorizontalAlign.Right : HorizontalAlign.Left,
        );
    }
  }

  for (var col = 0; col < columns.length; col++) {
    sheet.setColumnAutoFit(col);
  }

  return excel.encode()!;
}

List<int> generalXlsx(
  BuildContext context,
  List<Map<String, dynamic>> data,
  List<String> fields,
) {
  for (final field in fields) {
    if (!data[0].containsKey(field)) {
      throw Exception(
        'The specified field "$field" is missing from the data. '
        'Available fields are: ${data[0].keys.join(', ')}.',
      );
    }
  }

  final columns = <TColumn<Map<String, dynamic>>>[];
  for (final field in fields) {
    final numeric = data.isNotEmpty && data[0][field] is num;
    columns.add(
      TColumn<Map<String, dynamic>>(
        numeric: numeric,
        title: field.replaceAll('_', ' ').toUpperCase(),
        builder: (data, index) => data.containsKey(field)
            ? (data[field] ?? '-')
            : 'Error: Field "$field" not found',
      ),
    );
  }

  final bytes = simpleExcel<Map<String, dynamic>>(
    context: context,
    data: data,
    columns: columns,
  );
  return bytes;
}
