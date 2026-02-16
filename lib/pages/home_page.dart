import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lafresca/pages/programacion_page.dart';
import 'package:provider/provider.dart';
import '../providers/radio_provider.dart';
import '../providers/programacion_provider.dart';
import 'package:animated_widgets/animated_widgets.dart';
import 'package:marquee/marquee.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _showLogo = false;
  bool _showBottomContent = false;
  bool _showImage = false;

  final Map<String, String> socialMediaLinks = {
    'Instagram': 'https://www.instagram.com/lafrescafm',
    'TikTok': 'https://www.tiktok.com/@lafrescafm',
    'Facebook': 'https://www.facebook.com/lafresca.es',
    'X (Twitter)': 'https://x.com/frescafm',
  };

  @override
  void initState() {
    super.initState();
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _showLogo = true;
    });
    await Future.delayed(const Duration(milliseconds: 700));
    setState(() {
      _showBottomContent = true;
    });
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _showImage = true;
    });
  }

  void _openSocialMediaDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Síguenos en',
            style: TextStyle(
              fontFamily: 'CyGrotesk',
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: socialMediaLinks.keys.map((social) {
              return ListTile(
                leading: Icon(_getSocialMediaIcon(social)),
                title: Text(
                  social,
                  style: const TextStyle(fontFamily: 'CyGrotesk', fontSize: 16),
                ),
                onTap: () async {
                  final url = socialMediaLinks[social];
                  if (await canLaunchUrl(Uri.parse(url!))) {
                    await launchUrl(
                      Uri.parse(url),
                      mode: LaunchMode.externalApplication,
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('No se pudo abrir $social')),
                    );
                  }
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  IconData _getSocialMediaIcon(String socialMedia) {
    switch (socialMedia) {
      case 'Instagram':
        return FontAwesomeIcons.instagram;
      case 'TikTok':
        return FontAwesomeIcons.tiktok;
      case 'Facebook':
        return FontAwesomeIcons.facebook;
      case 'X (Twitter)':
        return FontAwesomeIcons.twitter;
      default:
        return FontAwesomeIcons.link;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      body: Stack(
        children: [
          // Fondo principal
          Positioned.fill(
            child: Image.asset(
              'assets/bg.png',
              fit: BoxFit.cover,
            ),
          ),

          // Logo fijo en la parte superior con animación de desvanecimiento
          Positioned(
            top: MediaQuery.of(context).padding.top + 0,
            left: 0,
            right: 0,
            child: OpacityAnimatedWidget.tween(
              opacityEnabled: 1,
              opacityDisabled: 0,
              enabled: _showLogo,
              duration: const Duration(milliseconds: 800),
              child: Center(
                child: Image.asset(
                  'assets/logo.png',
                  width: screenWidth * 0.6,
                  height: 60,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // Imagen del micrófono o programa en directo con desvanecimiento
          Positioned(
            top: MediaQuery.of(context).padding.top + 70,
            bottom: screenHeight * 0.2,
            left: 0,
            right: 0,
            child: OpacityAnimatedWidget.tween(
              opacityEnabled: 1,
              opacityDisabled: 0,
              enabled: _showImage,
              duration: const Duration(milliseconds: 700),
              child: Consumer<ProgramacionProvider>(
                builder: (context, provider, _) {
                  final programaEnDirecto = provider.programaEnDirecto;
                  final imagenPrograma = programaEnDirecto?['imagen'];
                  return Image.network(
                    imagenPrograma ?? 'assets/microfono.png',
                    fit: BoxFit.fitHeight,
                    alignment: Alignment.topCenter,
                    opacity: AlwaysStoppedAnimation(0.8),
                    errorBuilder: (context, error, stackTrace) {
                      return Image.asset(
                        'assets/microfono.png',
                        fit: BoxFit.fitHeight,
                        opacity: AlwaysStoppedAnimation(0.8),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // Fondo inferior con contenido y animación de slide up
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: TranslationAnimatedWidget.tween(
              enabled: _showBottomContent,
              translationDisabled: const Offset(0, 200),
              translationEnabled: const Offset(0, 0),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOut,
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/wavesbg_corregido.png'),
                    fit: BoxFit.fill,
                    alignment: Alignment.topCenter,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).padding.bottom + 0,
                    top: 16,
                    left: 16,
                    right: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Indicador "EN DIRECTO" y canción sonando
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          // Fondo oscuro para el título y el artista
                          Consumer<RadioProvider>(
                            builder: (context, provider, _) {
                              return Container(
                                width: isTablet
                                    ? screenWidth * 0.5
                                    : screenWidth * 0.85,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 24,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(255, 37, 37, 37),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Column(
                                  children: [
                                    ScrollingText(
                                      text: provider.currentTrackTitle,
                                      textStyle: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontFamily: 'CyGrotesk',
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    ScrollingText(
                                      text: provider.currentTrackArtist,
                                      textStyle: const TextStyle(
                                        fontFamily: 'CyGrotesk',
                                        color: Color.fromARGB(
                                            217, 255, 255, 255),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          // Indicador "EN DIRECTO" centrado
                          Positioned(
                            top: -25,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(50),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(
                                    Icons.graphic_eq,
                                    size: 16,
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'SONANDO AHORA',
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: 13,
                                      fontFamily: 'Gretaros',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Información del programa en directo
                      Consumer<ProgramacionProvider>(
                        builder: (context, provider, _) {
                          final programaEnDirecto = provider.programaEnDirecto;
                          return Column(
                            children: [
                              Text(
                                programaEnDirecto?['programa'] ??
                                    'Éxitos Frescos',
                                style: const TextStyle(
                                  fontFamily: 'CyGrotesk',
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                  fontSize: 30,
                                ),
                              ),
                              const SizedBox(height: 0),
                              Text(
                                programaEnDirecto?['texto2'] ?? 'NON-STOP',
                                style: const TextStyle(
                                  fontFamily: 'CyGrotesk',
                                  fontWeight: FontWeight.w500,
                                  color: Color.fromARGB(198, 0, 0, 0),
                                  fontSize: 20,
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Barra de controles
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                         // Botón Play/Pause
Consumer<RadioProvider>(
  builder: (context, provider, _) {
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Container(
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          color: provider.isPlaying
              ? const Color(0xFFFF4D4D)
              : const Color(0xFF4CAF50),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: Icon(
            provider.isPlaying ? Icons.stop : Icons.play_arrow,
            color: Colors.white,
          ),
          iconSize: 40,
          onPressed: () async {
            await provider.togglePlayPause();
          },
        ),
      ),
    );
  },
),
                          // Menú a la derecha con íconos más juntos y margen
                          Padding(
                            padding: const EdgeInsets.only(right: 20),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const FaIcon(FontAwesomeIcons.clock),
                                  color: Colors.black54,
                                  iconSize: 36,
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              const ProgramacionPage()),
                                    );
                                  },
                                ),
                                const SizedBox(width: 12), // Separación entre iconos
                                IconButton(
                                  icon: const FaIcon(FontAwesomeIcons.shareNodes),
                                  color: Colors.black54,
                                  iconSize: 36,
                                  onPressed: () {
                                    _openSocialMediaDialog(context);
                                  },
                                ),
                                const SizedBox(width: 12), // Separación entre iconos
                                IconButton(
                                  icon: const FaIcon(FontAwesomeIcons.whatsapp),
                                  color: Colors.black54,
                                  iconSize: 36,
                                  onPressed: () async {
                                    const whatsappUrl =
                                        'whatsapp://send?phone=34622905060';

                                    if (await canLaunchUrl(
                                        Uri.parse(whatsappUrl))) {
                                      await launchUrl(Uri.parse(whatsappUrl),
                                          mode: LaunchMode.externalApplication);
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              'No se puede abrir WhatsApp. ¿Está instalado?'),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget para manejar textos con desplazamiento automático solo si son muy largos
class ScrollingText extends StatelessWidget {
  final String text;
  final TextStyle textStyle;

  const ScrollingText({
    super.key,
    required this.text,
    required this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textPainter = TextPainter(
          text: TextSpan(text: text, style: textStyle),
          maxLines: 1,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: constraints.maxWidth);

        if (textPainter.didExceedMaxLines) {
          // Si el texto no cabe, activa el desplazamiento
          return SizedBox(
            height: textStyle.fontSize! + 4,
            child: Marquee(
              text: text,
              style: textStyle,
              scrollAxis: Axis.horizontal,
              blankSpace: 30.0,
              velocity: 40.0,
              pauseAfterRound: const Duration(seconds: 1),
            ),
          );
        } else {
          // Si el texto cabe, simplemente muestra el texto
          return Text(
            text,
            style: textStyle,
            overflow: TextOverflow.ellipsis,
          );
        }
      },
    );
  }
}