import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const AiboApp());
}

class AiboApp extends StatelessWidget {
  const AiboApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const SoundCommander()
  );
}

class SoundCommander extends StatefulWidget {
  const SoundCommander({super.key});
  @override
  State<SoundCommander> createState() => _SoundCommanderState();
}

class _SoundCommanderState extends State<SoundCommander> {
  final AudioPlayer player = AudioPlayer();
  int activeLedIndex = -1;

  // Exact de lijst van je screenshot, gesorteerd voor een logische grid
  final Map<String, String> _soundFiles = {
    "SIT": "sitdown.mp3",
    "FORWARD": "moveforward.mp3",
    "STAND": "standup.mp3",
    "LEFT": "turnleft.mp3",
    "STOP": "stop.mp3",
    "RIGHT": "turnright.mp3",
    "L-KICK": "leftkick.mp3",
    "BACKWARD": "moveback.mp3",
    "R-KICK": "rightkick.mp3",
    "PICKUP": "pickup.mp3",
    "LAYDOWN": "laydown.mp3",
    "RELEASE": "release.mp3",
    "JOY": "joy.mp3",
    "SAD": "sad.mp3",
    "VOL+": "raisvolume.mp3", // Positie 15 (Rechterkolom)
    "SHOW 1": "show1.mp3",
    "PERF 1": "performance1.mp3",
    "VOL-": "lowervolume.mp3", // Positie 18 (Onder VOL+)
    "GAME": "game.mp3",
    "SLEEP": "sleepmode.mp3",
    "TRACK": "balltrackingtoggle.mp3",
  };

  @override
  void initState() {
    super.initState();
    player.setReleaseMode(ReleaseMode.stop);
  }

  void playCommand(String label) async {
    String? fileName = _soundFiles[label];
    if (fileName == null) return;

    HapticFeedback.lightImpact();

    await player.stop();
    await player.setSource(AssetSource('sounds/$fileName'));
    // Direct skippen naar de audio na de 1s stilte
    await player.seek(const Duration(seconds: 1));
    player.resume();

    _animateLeds();
  }

  void _animateLeds() async {
    for (int i = 0; i < 4; i++) {
      if (!mounted) return;
      setState(() => activeLedIndex = i);
      await Future.delayed(const Duration(milliseconds: 120));
    }
    setState(() => activeLedIndex = -1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 15),
            _buildLedPanel(),
            const SizedBox(height: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.3,
                  ),
                  itemCount: _soundFiles.length,
                  itemBuilder: (context, index) {
                    String label = _soundFiles.keys.elementAt(index);
                    return _buildCommandButton(label);
                  },
                ),
              ),
            ),
            _buildFixedFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildCommandButton(String label) {
    return GestureDetector(
      onTapDown: (_) => playCommand(label),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(8), topRight: Radius.circular(8),
            bottomLeft: Radius.circular(22), bottomRight: Radius.circular(22),
          ),
          border: Border.all(color: Colors.black, width: 1.5),
          boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(0, 2))],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildLedPanel() => Container(
    margin: const EdgeInsets.symmetric(horizontal: 20),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black)
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(children: List.generate(4, (i) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 10, height: 10,
          decoration: BoxDecoration(
            color: activeLedIndex >= i ? Colors.greenAccent : Colors.black,
            shape: BoxShape.circle,
            boxShadow: activeLedIndex >= i ? [const BoxShadow(color: Colors.green, blurRadius: 5)] : [],
          ),
        ))),
        _sendButton(),
      ],
    ),
  );

  Widget _sendButton() => Container(
    width: 40, height: 40,
    decoration: BoxDecoration(
      color: Colors.red[900],
      shape: BoxShape.circle,
      border: Border.all(color: Colors.black),
      boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(0, 1))],
    ),
    child: const Center(child: Text("SEND", style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold))),
  );

  Widget _buildFixedFooter() => Container(
    padding: const EdgeInsets.only(bottom: 20, top: 10),
    child: Column(
      children: [
        Image.asset(
            'assets/images/aibologo.png',
            height: 35,
            errorBuilder: (c,e,s) => const Text("A I B O", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 6, color: Colors.white10))
        ),
        const SizedBox(height: 4),
        const Text("ERA-201B1", style: TextStyle(fontSize: 9, color: Colors.white10, letterSpacing: 2.5)),
      ],
    ),
  );
}