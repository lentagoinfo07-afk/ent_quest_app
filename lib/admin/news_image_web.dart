import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<(Uint8List, String)?> pickNewsImage() async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/jpeg,image/png,image/webp';
  final choice = Completer<web.File?>();
  input.onChange.first.then((_) {
    if (!choice.isCompleted) choice.complete(input.files?.item(0));
  });
  input.addEventListener(
    'cancel',
    ((web.Event _) {
      if (!choice.isCompleted) choice.complete(null);
    }).toJS,
  );
  input.click();
  final file = await choice.future;
  if (file == null) return null;
  if (file.size > 3145728 ||
      !['image/png', 'image/jpeg', 'image/webp'].contains(file.type)) {
    throw const FormatException();
  }
  final bytes = (await file.arrayBuffer().toDart).toDart.asUint8List();
  return (bytes, file.type);
}
