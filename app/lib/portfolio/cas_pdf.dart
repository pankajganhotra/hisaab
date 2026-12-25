import 'package:pdfrx/pdfrx.dart';

class WrongPassword implements Exception {
  const WrongPassword();
}

/// Text of every page, extracted on the phone. The password is used once and never stored.
Future<String> casPdfText(String path, String password) async {
  var tried = false;
  PdfDocument doc;
  try {
    doc = await PdfDocument.openFile(
      path,
      passwordProvider: () {
        if (tried) return null;
        tried = true;
        return password;
      },
    );
  } on PdfPasswordException {
    throw const WrongPassword();
  }
  try {
    final b = StringBuffer();
    for (var i = 1; i <= doc.pages.length; i++) {
      final t = await doc.pages[i - 1].loadText();
      b.writeln(t?.fullText ?? '');
    }
    return b.toString();
  } finally {
    await doc.dispose();
  }
}
