/// Data import (pure Dart): CSV (encoding + delimiter detection), XLSX,
/// legacy XLS (BIFF8), JSON, and column mapping onto template fields.
library;

export 'src/csv/csv_importer.dart';
export 'src/csv/csv_parser.dart';
export 'src/csv/text_decoding.dart';
export 'src/import_contracts.dart';
export 'src/json/json_importer.dart';
export 'src/mapping/column_mapper.dart';
export 'src/mapping/synonyms.dart';
export 'src/products/product_record.dart';
export 'src/products/product_table.dart';
export 'src/table_result.dart';
export 'src/xls/biff_reader.dart';
export 'src/xls/xls_importer.dart';
export 'src/xlsx/xlsx_dates.dart';
export 'src/xlsx/xlsx_importer.dart';
export 'src/xlsx/xlsx_reader.dart';
