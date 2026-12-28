import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

Future<String?> pickCsv() async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = '.csv,text/csv';
  final selected = Completer<web.File?>();
  input.onChange.first.then((_) {
    selected.complete(input.files?.item(0));
  });
  input.addEventListener(
    'cancel',
    ((web.Event e) {
      selected.complete(null);
    }).toJS,
  );
  input.click();
  final file = await selected.future;
  if (file == null) return null;
  return utf8.decode((await file.arrayBuffer().toDart).toDart.asUint8List());
}

void downloadCsv(String value) {
  web.HTMLAnchorElement()
    ..href = Uri.dataFromString(
      value,
      mimeType: 'text/csv',
      encoding: utf8,
    ).toString()
    ..download = 'questions.csv'
    ..click();
}
