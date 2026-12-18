import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/game_provider.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  } on PlatformException {
    // Some platforms (including browsers) may not support orientation locking.
  } on UnsupportedError {
    // Continue launching when the host does not expose this system feature.
  }

  try {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  } on PlatformException {
    // Continue with the system UI visible if immersive mode is unavailable.
  } on UnsupportedError {
    // Continue launching when the host does not expose this system feature.
  }

  runApp(ChangeNotifierProvider(
    create: (_) => GameProvider()..loadPlayers(),
    child: const LaoPartyApp(),
  ));
}

class LaoPartyApp extends StatelessWidget {
  const LaoPartyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'VODS',
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF121212),
          colorScheme: const ColorScheme.dark(
              surface: Color(0xFF1E1E1E),
              primary: Color(0xFFFF9800),
              secondary: Color(0xFFFF1744)),
          inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF1E1E1E),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
        ),
        home: const HomeScreen(),
      );
}
