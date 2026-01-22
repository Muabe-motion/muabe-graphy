import 'package:example/router.dart';
import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

void main() {
  runApp(const MainApp());

  initializeReflectable();
  initializeReflectableRoles();
  initializeReflectableCombine();
  initializeReflectableActor();
  initializeReflectableScene();
  initializeReflectableDetector();
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
    );
  }
}
