import 'package:example/airpod.dart';
import 'package:example/airpod_reflect.dart';
import 'package:example/chestnut-book/chestnut1.dart';
import 'package:example/chestnut-book/chestnut2.dart';
import 'package:example/chestnut-book/cover.dart';
import 'package:example/chu_screen.dart';
import 'package:example/coffe.dart';
import 'package:example/collision/collision_actor.dart';
import 'package:example/dino.screen.dart';
import 'package:example/display_discompose.dart';
import 'package:example/display_rotate.dart';
import 'package:example/editor.dart';
import 'package:example/gif_sample.dart';
import 'package:example/giselle_screen.dart';
import 'package:example/hanjin_screen.dart';
import 'package:example/home_screen.dart';
import 'package:example/door_open.dart';
import 'package:example/ive_screen.dart';
import 'package:example/karina_screen.dart';
import 'package:example/layer_test.dart';
import 'package:example/lottie.dart';
import 'package:example/monalisa.dart';
import 'package:example/multi.dart';
import 'package:example/plave_screen.dart';
import 'package:example/poop_test.dart';
import 'package:example/pose_test.dart';
import 'package:example/renewal.dart';
import 'package:example/running_lion.dart';
import 'package:example/sample_screen.dart';
import 'package:example/section_control_no_screen.dart';
import 'package:example/section_control_screen.dart';
import 'package:example/sound_test.dart';
import 'package:example/sun_and_wind.dart';
import 'package:example/transparent.test.dart';
import 'package:example/tws_screen.dart';
import 'package:example/video_branch_test.dart';
import 'package:example/walk_person.dart';
import 'package:example/webp_sample.dart';
import 'package:example/winter_screen.dart';
import 'package:example/winter_switch_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GoRouter router = GoRouter(
  initialLocation: '/layer',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const MultiActorTestScreen();
      },
    ),
    GoRoute(
      path: '/editor',
      builder: (BuildContext context, GoRouterState state) {
        return const EditorTestScreen();
      },
    ),
    GoRoute(
      path: '/layer',
      builder: (BuildContext context, GoRouterState state) {
        return const LayerTestScreen();
      },
    ),
    GoRoute(
      path: '/transparent',
      builder: (BuildContext context, GoRouterState state) {
        return const TransparentTestScreen();
      },
    ),
    GoRoute(
      path: '/coffe',
      builder: (BuildContext context, GoRouterState state) {
        return const CoffeScreen();
      },
    ),
    GoRoute(
      path: '/collision-actor',
      builder: (BuildContext context, GoRouterState state) {
        return const CollisionActorScreen();
      },
    ),
    GoRoute(
      path: '/dino',
      builder: (BuildContext context, GoRouterState state) {
        return const DinoScreen();
      },
    ),
    GoRoute(
      path: '/renewal',
      builder: (BuildContext context, GoRouterState state) {
        return const Renewal();
      },
    ),
    GoRoute(
      path: '/monalisa',
      builder: (BuildContext context, GoRouterState state) {
        return const Monalisa();
      },
    ),
    GoRoute(
      path: '/video-branch',
      builder: (BuildContext context, GoRouterState state) {
        return const VideoBranchTest();
      },
    ),
    GoRoute(
      path: '/pose_test',
      builder: (BuildContext context, GoRouterState state) {
        return PoseTest();
      },
    ),
    GoRoute(
      path: '/sound_test',
      builder: (BuildContext context, GoRouterState state) {
        return SoundTest();
      },
    ),
    GoRoute(
      path: '/home',
      builder: (BuildContext context, GoRouterState state) {
        return const HomeScreen();
      },
    ),
    GoRoute(
      path: '/sample',
      builder: (BuildContext context, GoRouterState state) {
        return const SampleScreen();
      },
    ),
    GoRoute(
      path: '/door',
      builder: (BuildContext context, GoRouterState state) {
        return const DoorOpen();
      },
    ),
    GoRoute(
      path: '/walk',
      builder: (BuildContext context, GoRouterState state) {
        return const WalkPerson();
      },
    ),
    GoRoute(
      path: '/lion',
      builder: (BuildContext context, GoRouterState state) {
        return const RunningLion();
      },
    ),
    GoRoute(
      path: '/lottie',
      builder: (BuildContext context, GoRouterState state) {
        return const WalkingRobotLottie();
      },
    ),
    GoRoute(
      path: '/gif',
      builder: (BuildContext context, GoRouterState state) {
        return const GifSample();
      },
    ),
    GoRoute(
      path: '/webp',
      builder: (BuildContext context, GoRouterState state) {
        return const WebPSample();
      },
    ),
    GoRoute(
      path: '/sun_and_wind',
      builder: (BuildContext context, GoRouterState state) {
        return const SunAndWind();
      },
    ),
    GoRoute(
      path: '/airpod',
      builder: (BuildContext context, GoRouterState state) {
        return const AirpodScreen();
      },
    ),
    GoRoute(
      path: '/airpod-reflect',
      builder: (BuildContext context, GoRouterState state) {
        return const ReflectAirpodScreen();
      },
    ),
    GoRoute(
      path: '/display-discompose',
      builder: (BuildContext context, GoRouterState state) {
        return const DisplayDiscompose();
      },
    ),
    GoRoute(
      path: '/display-rotate',
      builder: (BuildContext context, GoRouterState state) {
        return const DisplayRotate();
      },
    ),
    GoRoute(
      path: '/section',
      builder: (BuildContext context, GoRouterState state) {
        return const SectionControlScreen();
      },
    ),
    GoRoute(
      path: '/section-no',
      builder: (BuildContext context, GoRouterState state) {
        return const SectionControlNoSectionScreen();
      },
    ),
    GoRoute(
      path: '/winter',
      builder: (BuildContext context, GoRouterState state) {
        return const WinterJelly();
      },
    ),
    GoRoute(
      path: '/winter_switch',
      builder: (BuildContext context, GoRouterState state) {
        return const WinterSwitchScreen();
      },
    ),
    GoRoute(
      path: '/karina',
      builder: (BuildContext context, GoRouterState state) {
        return const KarinaScreen();
      },
    ),
    GoRoute(
      path: '/giselle',
      builder: (BuildContext context, GoRouterState state) {
        return const GiselleScreen();
      },
    ),
    GoRoute(
      path: '/hanjin',
      builder: (BuildContext context, GoRouterState state) {
        return const HanjinScreen();
      },
    ),
    GoRoute(
      path: '/chu',
      builder: (BuildContext context, GoRouterState state) {
        return const ChuScreen();
      },
    ),
    GoRoute(
      path: '/ive',
      builder: (BuildContext context, GoRouterState state) {
        return const IveScreen();
      },
    ),
    GoRoute(
      path: '/tws',
      builder: (BuildContext context, GoRouterState state) {
        return const TwsScreen();
      },
    ),
    GoRoute(
      path: '/plave',
      builder: (BuildContext context, GoRouterState state) {
        return const PlaveScreen();
      },
    ),
    GoRoute(
      path: '/chestnut',
      builder: (BuildContext context, GoRouterState state) {
        return const Cover();
      },
      routes: [
        GoRoute(
          path: '/1',
          builder: (BuildContext context, GoRouterState state) {
            return const RaccoonMan1();
          },
        ),
        GoRoute(
          path: '/2',
          builder: (BuildContext context, GoRouterState state) {
            return const RaccoonMan2();
          },
        ),
      ],
    ),
    GoRoute(
      path: '/poop_test',
      builder: (BuildContext context, GoRouterState state) {
        return const PoopTest();
      },
    )
  ],
);
