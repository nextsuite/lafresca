import 'package:flutter/material.dart';
import 'package:simple_connection_checker/simple_connection_checker.dart';

class NoInternetPage extends StatelessWidget {
  const NoInternetPage({super.key});

  Future<void> _retry(BuildContext context) async {
    final hasInternet = await SimpleConnectionChecker.isConnectedToInternet();
    if (hasInternet) {
      Navigator.pushReplacementNamed(context, 'home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/bg.png',
            fit: BoxFit.cover,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off,
                size: 100,
                color: Colors.white,
              ),
              const SizedBox(height: 16),
              const Text(
                'Sin conexión a Internet',
                style: TextStyle(
                  fontFamily: 'CyGrotesk',
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _retry(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Reintentar',
                  style: TextStyle(
                    fontFamily: 'CyGrotesk',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}