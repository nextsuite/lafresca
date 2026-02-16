import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class NativeControls {
  static const MethodChannel _channel = MethodChannel('update_now_playing');

  static Future<void> updateNowPlaying(String title, String artist) async {
    try {
      await _channel.invokeMethod('updateNowPlaying', {
        'title': title,
        'artist': artist,
      });
    } catch (e) {
      debugPrint("Error al actualizar metadatos: $e");
    }
  }
}