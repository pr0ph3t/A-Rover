import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/rover_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AkbarRoverApp());
}

/// Root widget of the A Rover Controller application.
///
/// Sets up:
/// • [ChangeNotifierProvider] with [RoverProvider] at the tree root so every
///   descendant can access rover state and actions.
/// • Material 3 dark theme seeded from [Colors.blue] for a clean, readable
///   dark UI that works well in bright outdoor environments.
class AkbarRoverApp extends StatelessWidget {
  const AkbarRoverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RoverProvider(),
      child: MaterialApp(
        title: 'A Rover Controller',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.blue,
          brightness: Brightness.dark,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
