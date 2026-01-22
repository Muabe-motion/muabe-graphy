import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Cover extends StatelessWidget {
  const Cover({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset('assets/images/raccoon/cover.png'),
      ),
      floatingActionButton: SizedBox(
        height: 70,
        width: 70,
        child: FloatingActionButton(
          onPressed: () {
            context.push('/chestnut/1');
          },
          child: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 30,
          ),
        ),
      ),
    );
  }
}
