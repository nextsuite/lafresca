import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/programacion_provider.dart';

class ProgramacionPage extends StatefulWidget {
  const ProgramacionPage({super.key});

  @override
  _ProgramacionPageState createState() => _ProgramacionPageState();
}

class _ProgramacionPageState extends State<ProgramacionPage> {
  int _selectedDay = DateTime.now().weekday; // Día actual (1=Lunes, ..., 7=Domingo)
  final int _currentHour = DateTime.now().hour; // Hora actual

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Programación',
          style: TextStyle(
            fontFamily: 'Gretaros',
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 34, 34, 34),
        iconTheme: const IconThemeData(
          color: Colors.white, // Cambiar iconos del AppBar a blanco
        ),
      ),
      body: Column(
        children: [
          // Barra de selección de día
          Container(
            color: const Color.fromARGB(255, 216, 215, 215),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (index) {
                final dayName = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'][index];
                final dayIndex = index + 1; // 1 = Lunes, ..., 7 = Domingo
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDay = dayIndex;
                    });
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        dayName,
                        style: TextStyle(
                          fontFamily: 'CyGrotesk',
                          fontWeight: _selectedDay == dayIndex ? FontWeight.bold : FontWeight.normal,
                          fontSize: 16,
                          color: _selectedDay == dayIndex
                              ? const Color.fromARGB(255, 255, 35, 90)
                              : Colors.black,
                        ),
                      ),
                      if (_selectedDay == dayIndex)
                        const SizedBox(height: 4),
                      if (_selectedDay == dayIndex)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color.fromARGB(255, 255, 35, 90),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),

          // Lista de programación
          Expanded(
            child: Consumer<ProgramacionProvider>(
              builder: (context, provider, _) {
                final programacion = provider.programacion;
                if (programacion == null || programacion.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Filtrar programación por el día seleccionado
                final programacionFiltrada = programacion.where((programa) {
                  final dias = (programa['dia'] as String)
                      .split(',')
                      .map((d) => int.tryParse(d.trim()))
                      .whereType<int>()
                      .toList();
                  return dias.contains(_selectedDay);
                }).toList();

                if (programacionFiltrada.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay programación para este día.',
                      style: TextStyle(
                        fontFamily: 'CyGrotesk',
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: programacionFiltrada.length,
                  itemBuilder: (context, index) {
                    final programa = programacionFiltrada[index];

                    // Verifica si el programa está en directo
                    final isLive = programa['en_directo'] == '1' &&
                        _selectedDay == DateTime.now().weekday &&
                        int.parse(programa['inicio']) <= _currentHour &&
                        int.parse(programa['final']) > _currentHour;

                    final isEven = index % 2 == 0;

                    return Container(
                      color: isLive
                          ? const Color.fromARGB(255, 255, 35, 90) // Fondo rosado para en directo
                          : isEven
                              ? Colors.white
                              : const Color(0xFFF5F5F5), // Alternar colores
                      padding: const EdgeInsets.symmetric(
                        vertical: 16, // Espaciado vertical
                        horizontal: 18, // Espaciado lateral
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Horario
                          Padding(
                            padding: const EdgeInsets.only(right: 18, left: 8),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${programa['inicio']}:00',
                                  style: TextStyle(
                                    fontFamily: 'CyGrotesk',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: isLive ? Colors.white : Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 0),
                                Text(
                                  '${programa['final']}:00',
                                  style: TextStyle(
                                    fontFamily: 'CyGrotesk',
                                    fontSize: 16,
                                    color: isLive ? Colors.white : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Imagen y detalles
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Imagen del programa con fondo
                                Container(
                                  decoration: BoxDecoration(
                                    color: isLive
                                        ? const Color.fromARGB(92, 255, 255, 255)
                                        : const Color.fromARGB(255, 255, 229, 229),
                                    shape: BoxShape.circle,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(50),
                                    child: Image.network(
                                      programa['imagen'],
                                      width: 80,
                                      height: 80,
                                       fit: (programa['imagen'] ==
                            'https://www.lafresca.fm/api/app/imagenes/micro.png' || programa['imagen'] ==
                            'https://www.lafresca.fm/api/app/imagenes/modofinde.png')
                        ? BoxFit.contain
                        : BoxFit.cover,
                                      alignment: Alignment.topCenter,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Image.asset(
                                          'assets/microfono.png',
                                          width: 80,
                                          height: 80,
                                          fit: BoxFit.contain,
                                          alignment: Alignment.topCenter,
                                        );
                                      },
                                    ),
                                  ),
                                ),

                                // Título, subtítulo y "EN DIRECTO" (si aplica)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        if (isLive)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const BlinkingDot(),
                                              const SizedBox(width: 4),
                                              const Text(
                                                'EN DIRECTO',
                                                style: TextStyle(
                                                  fontFamily: 'CyGrotesk',
                                                  fontSize: 12,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        Text(
                                          programa['programa'],
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontFamily: 'CyGrotesk',
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: isLive ? Colors.white : Colors.black,
                                          ),
                                        ),
                                        const SizedBox(height: 0),
                                        Text(
                                          programa['texto2'],
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontFamily: 'CyGrotesk',
                                            fontSize: 16,
                                            color: isLive ? Colors.white : Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget para el punto de "EN DIRECTO" parpadeante
class BlinkingDot extends StatefulWidget {
  const BlinkingDot({super.key});

  @override
  _BlinkingDotState createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<BlinkingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}