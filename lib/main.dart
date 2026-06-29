import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tp_game_yt/game/tp_game.dart';

import 'ui/loading_overlay.dart';

void main() {
  runApp(const TPGameApp());
}

class TPGameApp extends StatelessWidget {
  const TPGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dolphware TP Game',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: GameWidget(
          game: TpGame(),
          loadingBuilder: (_) {
            return const Center(child: CircularProgressIndicator());
          },
          overlayBuilderMap: {
            TpGame.loadingOverlay: (_, game) {
              return const LoadingOverlay();
            },
          },
        ),
      ),
    );
  }
}
