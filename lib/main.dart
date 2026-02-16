import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:simple_connection_checker/simple_connection_checker.dart';
import 'package:provider/provider.dart';
import 'providers/radio_provider.dart';
import 'providers/programacion_provider.dart';
import 'pages/home_page.dart';
import 'pages/no_internet_page.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

// **ESCUCHAR EL EVENTO DE CIERRE DESDE ANDROID**
const MethodChannel methodChannel = MethodChannel("radio_state_channel");

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  OneSignal.initialize("42f396e7-a773-4212-b2a1-fe6e821eb1dd");
  OneSignal.Notifications.requestPermission(true);

  // Comprueba la conexión al iniciar la app
  final hasInternet = await SimpleConnectionChecker.isConnectedToInternet();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RadioProvider()),
        ChangeNotifierProvider(create: (_) => ProgramacionProvider()),
      ],
      child: MyApp(initialRoute: hasInternet ? 'home' : 'noInternet'),
    ),
  );

// 🔹 Escuchar eventos desde Android
  methodChannel.setMethodCallHandler((call) async {
    if (call.method == "ACTION_CLOSE_APP") {
      debugPrint("📢 Evento recibido en Flutter v323222: ${call.method}");
      exit(0);
    }
  });
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: initialRoute,
      routes: {
        'home': (context) => const HomePage(),
        'noInternet': (context) => const NoInternetPage(),
      },
    );
  }
}