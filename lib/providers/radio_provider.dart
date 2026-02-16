import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:radio_player/radio_player.dart';
import 'package:http/http.dart' as http;
import '../utils/native_controls.dart';

class RadioProvider with ChangeNotifier {
  final RadioPlayer _radioPlayer = RadioPlayer();

  bool isPlaying = false;
  String currentTrackTitle = "Sin información";
  String currentTrackArtist = "Artista desconocido";
  Timer? _timer;

  RadioProvider() {
    _initializeRadio();
    _startFetchingNowPlaying();
  }
  

Future<void> _initializeRadio() async {
  try {
    // Configurar la fuente real
    await _radioPlayer.setChannel(
      title: "EN DIRECTO",
      url: "https://stream.produccionesdale.com/listen/lafresca/moviles",
      imagePath: "assets/cover.png",
    );
    

    // Activar autoplay
    await _radioPlayer.play(); // Añadir esta línea para empezar automáticamente.

    isPlaying = true;
    notifyListeners();
  } catch (e) {
    debugPrint("Error inicializando RadioPlayer: $e");
  }
}

  /// Alterna entre “Stop” (buffer dummy) y “Play” (streaming real).
  Future<void> togglePlayPause() async {
    try {
      if (isPlaying) {
        // Cambiar a pausa utilizando un streaming inexistente (dummy)
        await _radioPlayer.setChannel(
          title: "¡DALE AL PLAY!",
          url: "https://127.0.0.0:0", // Streaming dummy
          imagePath: "assets/cover.png",
        );
        await _radioPlayer.pause();
        isPlaying = false;


      } else {
        // Volver al streaming real y reproducir
        await _radioPlayer.setChannel(
          title: "laFRESCA",
          url: "https://stream.produccionesdale.com/listen/lafresca/moviles",
          imagePath: "assets/cover.png",
        );
        await _radioPlayer.play();
        isPlaying = true;
    
      }

      // Asegurar que la notificación se actualiza
    NativeControls.updateNowPlaying(
      isPlaying ? "laFRESCA" : "Pausado",
      isPlaying ? "Emisión en directo" : "Pulsa play para reanudar"
    );

      notifyListeners();
    } catch (e) {
      debugPrint("Error en togglePlayPause: $e");
    }
  }

  /// Cada 10 segundos, consulta la API de AzuraCast para obtener metadatos.
  void _startFetchingNowPlaying() {
    _fetchNowPlaying();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      _fetchNowPlaying();
    });
  }

  /// Llama a la API de AzuraCast para actualizar los datos de la canción actual.
  Future<void> _fetchNowPlaying() async {
    try {
      final response = await http.get(
        Uri.parse("https://stream.produccionesdale.com/api/nowplaying/lafresca"),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(utf8.decode(response.bodyBytes));
        final nowPlaying = decoded['now_playing']['song'];
        currentTrackTitle = nowPlaying['title'] ?? "Sin título";
        currentTrackArtist = nowPlaying['artist'] ?? "Artista desconocido";

        // Actualizar controles nativos
        NativeControls.updateNowPlaying(currentTrackTitle, currentTrackArtist);
      } else {
        currentTrackTitle = "Sin información";
        currentTrackArtist = "Artista desconocido";
      }
    } catch (e) {
      currentTrackTitle = "Error al obtener datos";
      currentTrackArtist = "";
      debugPrint("Error al obtener NowPlaying: $e");
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get trackInfo => "$currentTrackArtist - $currentTrackTitle";
}