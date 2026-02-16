import 'dart:convert';
import 'package:http/http.dart' as http;

class ProgramacionService {
  final String apiUrl = 'https://www.lafresca.fm/api/app/programacion.php';

  Future<Map<String, dynamic>> fetchProgramacion() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map<String, dynamic>) {
          return data; // Asegúrate de que sea un mapa
        } else {
          throw Exception('La respuesta no tiene el formato esperado.');
        }
      } else {
        throw Exception('Error en la respuesta de la API: ${response.statusCode}');
      }
    } catch (error) {
      throw Exception('Error al conectar con la API: $error');
    }
  }
}