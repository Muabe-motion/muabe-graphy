import 'package:example/router.dart';
import 'package:flutter/material.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 50,
          ),
          child: ListView(
            children: const [
              MenuButton(title: 'monalisa', route: '/monalisa'),
              MenuButton(title: 'pose', route: '/pose_test'),
              MenuButton(title: 'home', route: '/home'),
              MenuButton(title: 'hanjin', route: '/hanjin'),
              MenuButton(title: 'chu', route: '/chu'),
              MenuButton(title: 'ive', route: '/ive'),
              MenuButton(title: 'tws', route: '/tws'),
              MenuButton(title: 'plave', route: '/plave'),
              MenuButton(title: 'sample', route: '/sample'),
              MenuButton(title: 'door', route: '/door'),
              MenuButton(title: 'walk', route: '/walk'),
              MenuButton(title: 'lion', route: '/lion'),
              MenuButton(title: 'lottie', route: '/lottie'),
              MenuButton(title: 'gif', route: '/gif'),
              MenuButton(title: 'airpod', route: '/airpod'),
              MenuButton(
                title: 'display discompose',
                route: '/display-discompose',
              ),
              MenuButton(title: 'display rotate', route: '/display-rotate'),
              MenuButton(title: 'Human(section)', route: '/section'),
              MenuButton(title: 'Human(No section)', route: '/section-no'),
              MenuButton(title: 'Winter', route: '/winter'),
              MenuButton(title: 'Karina', route: '/karina'),
              MenuButton(title: 'Giselle', route: '/giselle'),
              MenuButton(title: 'Book', route: '/chestnut'),
            ],
          ),
        ),
      ),
    );
  }
}

class MenuButton extends StatelessWidget {
  final String title;
  final String route;

  const MenuButton({super.key, required this.title, required this.route});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        router.push(route);
      },
      child: Container(
        height: 80,
        width: 200,
        decoration: BoxDecoration(
          color: Colors.greenAccent,
          borderRadius: BorderRadius.circular(
            10,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
            ),
          ),
        ),
      ),
    );
  }
}
