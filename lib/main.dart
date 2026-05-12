import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Nieuwe import voor fullscreen
import 'package:audioplayers/audioplayers.dart';

void main() {
  // Zorg dat Flutter initialisatie klaar is voordat we de UI aanpassen
  WidgetsFlutterBinding.ensureInitialized();

  // Zet de app in fullscreen mode (verbergt status- en navigatiebalken)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const AiboApp());
}

class AiboApp extends StatelessWidget {
  const AiboApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const SoundBoard(),
    );
  }
}

class SoundBoard extends StatefulWidget {
  const SoundBoard({super.key});

  @override
  State<SoundBoard> createState() => _SoundBoardState();
}

class _SoundBoardState extends State<SoundBoard> {
  final AudioPlayer player = AudioPlayer();

  // Functie die de eerste seconde overslaat om white noise te negeren
  void playCommand(String fileName) async {
    await player.stop();
    await player.setSource(AssetSource('sounds/$fileName'));
    await player.seek(const Duration(seconds: 1));
    await player.resume();
  }

  // Helper voor de iconische ronde knoppen van de ERA-201B1
  Widget remoteButton(String label, String file, Color color, {double size = 80}) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => playCommand(file),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white12, width: 2),
              boxShadow: const [
                BoxShadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 4))
              ],
            ),
            child: const Icon(Icons.radio_button_checked, color: Colors.white24),
          ),
        ),
        const SizedBox(height: 8),
        Text(
            label,
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white54,
                letterSpacing: 1.2
            )
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A), // Iets dieper zwart/grijs
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 30),
            const Text(
                "SOUND COMMANDER",
                style: TextStyle(letterSpacing: 5, color: Colors.white24, fontSize: 16, fontWeight: FontWeight.w300)
            ),
            const Text(
                "ERA-201B1",
                style: TextStyle(letterSpacing: 2, color: Colors.white12, fontSize: 10)
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // TOP: Systeem functies
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        remoteButton('STOP', 'stop.mp3', Colors.red[900]!, size: 90),
                        remoteButton('SLEEP', 'sleepmode.mp3', Colors.indigo[900]!),
                      ],
                    ),

                    // MIDDLE: Acties
                    Wrap(
                      spacing: 25,
                      runSpacing: 25,
                      alignment: WrapAlignment.center,
                      children: [
                        remoteButton('SIT', 'sitdown.mp3', Colors.grey[850]!),
                        remoteButton('STAND', 'standup.mp3', Colors.grey[850]!),
                        remoteButton('BALL', 'balltrackingtoggle.mp3', Colors.teal[900]!),
                      ],
                    ),

                    // BOTTOM: Beweging
                    Column(
                      children: [
                        const Icon(Icons.arrow_drop_up, color: Colors.white10, size: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            remoteButton('LEFT', 'turnleft.mp3', const Color(0xFF2C2C2C)),
                            const SizedBox(width: 50),
                            remoteButton('RIGHT', 'turnright.mp3', const Color(0xFF2C2C2C)),
                          ],
                        ),
                        const Icon(Icons.arrow_drop_down, color: Colors.white10, size: 30),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // AIBO Logo onderaan
            Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: Opacity(
                opacity: 0.2, // Maakt het logo subtiel zoals op de originele behuizing
                child: Image.asset(
                  'assets/images/aibologo.png',
                  height: 35,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback als het logo niet gevonden wordt
                    return const Text(
                        "A I B O",
                        style: TextStyle(letterSpacing: 10, color: Colors.white24, fontWeight: FontWeight.bold)
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}