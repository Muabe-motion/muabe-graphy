import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class VideoBranchTest extends StatefulWidget {
  const VideoBranchTest({super.key});

  @override
  State<VideoBranchTest> createState() => _VideoBranchTestState();
}

class _VideoBranchTestState extends State<VideoBranchTest> {
  late VideoPlayerController player;

  @override
  void initState() {
    player = createVideoPlayer();
    player.loadAsset(
      [
        '/assets/videos/airpod.mp4',
      ],
      VideoSourceType.asset,
    ).then((_) {
      setState(() {});
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            player.isReady
                ? player.videoPlayer()
                : const CircularProgressIndicator(),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    player.play();
                  },
                  child: const Text('play'),
                ),
                TextButton(
                  onPressed: () {
                    player.pause();
                  },
                  child: const Text('pause'),
                ),
                TextButton(
                  onPressed: () {
                    player.seekTo(Duration(milliseconds: 2500));
                  },
                  child: const Text('seek'),
                ),
                TextButton(
                  onPressed: () {
                    print(player.position);
                  },
                  child: const Text('position'),
                ),
                TextButton(
                  onPressed: () {
                    print(player.duration);
                  },
                  child: const Text('duration'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
