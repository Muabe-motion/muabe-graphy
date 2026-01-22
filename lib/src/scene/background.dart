import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/model/models.dart';
import 'package:provider/provider.dart';

@SceneReflectable()
class Background extends StatefulWidget {
  final String asset;
  final int flex;

  const Background({
    required this.asset,
    this.flex = 1,
  });

  @override
  State<Background> createState() => _BackgroundState();
}

class _BackgroundState extends State<Background> with WidgetsBindingObserver {
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);

    super.initState();
  }

  @override
  void didChangeMetrics() {
    context.read<SceneModel>().notifyBackgroundChanged(context);
  }

  @override
  Widget build(BuildContext context) {
    final background = Image.asset(
      widget.asset,
    );

    context.read<SceneModel>().notifyBackgroundLoaded(
          background.image,
          context,
        );

    return Flexible(
      child: Stack(
        children: [
          background,
        ],
      ),
    );
  }
}
