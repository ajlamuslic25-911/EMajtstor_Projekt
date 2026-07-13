import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

// Globalne varijable su sada ovdje
int ulogovaniKorisnikId = 0;
String ulogovanaUloga = "";

String get baseUrl {
  if (kIsWeb) return 'http://localhost:5209';
  if (Platform.isAndroid) return 'http://10.0.2.2:5209';
  return 'http://localhost:5209';
}