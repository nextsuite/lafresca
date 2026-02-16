import 'dart:async';
import 'package:flutter/material.dart';
import '../services/programacion_service.dart';

class ProgramacionProvider with ChangeNotifier {
  final ProgramacionService _service = ProgramacionService();
  Map<String, dynamic>? _programaEnDirecto;
  List<dynamic>? _programacion;
  Timer? _timer; // Timer para actualización periódica

  Map<String, dynamic>? get programaEnDirecto => _programaEnDirecto;
  List<dynamic>? get programacion => _programacion;

  ProgramacionProvider() {
    fetchProgramacion(); // Cargar datos iniciales
    _startAutoRefresh(); // Iniciar la actualización periódica
  }

  Future<void> fetchProgramacion() async {
    try {
      final data = await _service.fetchProgramacion();
      _programaEnDirecto = data['programa_en_directo'];
      _programacion = data['programacion'] as List<dynamic>; // Manejo de la lista
      notifyListeners();
    } catch (error) {
      debugPrint('Error al obtener la programación: $error');
    }
  }

  void _startAutoRefresh() {
    // Actualizar cada 2 minutos
    _timer = Timer.periodic(const Duration(seconds: 40), (timer) {
      fetchProgramacion();
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cancelar el timer al eliminar el provider
    super.dispose();
  }
}