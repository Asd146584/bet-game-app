import 'package:flutter/foundation.dart';
import '../../providers/user_provider.dart';
import 'physics/plinko_world.dart';
import 'physics/plinko_physics.dart';

class PlinkoController extends ChangeNotifier {
  final PlinkoWorld world;
  final void Function(int win) onWin;

  int _bet = 1;
  bool _isPlaying = false;

  PlinkoController({
    required this.world,
    required this.onWin,
  });

  int get bet => _bet;
  bool get isPlaying => _isPlaying;

  // ---------------------------------------------------------------------------
  // 💰 СТАВКА
  // ---------------------------------------------------------------------------
  void setBet(int value) {
    if (_isPlaying) return;
    _bet = value;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // 🎯 PLAY
  // ---------------------------------------------------------------------------
  void playBall() {
    if (_isPlaying) return;

    _isPlaying = true;
    notifyListeners();

    final targetSlot = (world.config.slots - 1) ~/ 2;

    world.spawnBall(
      targetSlot: targetSlot,
      onFinished: _onBallFinished,
    );
  }

  // ---------------------------------------------------------------------------
  // 🟢 КОНЕЦ ПОЛЁТА
  // ---------------------------------------------------------------------------
  void _onBallFinished(PlinkoPhysics physics) {
    final slot = _slotFromX(physics.position.dx);
    final multiplier = world.config.multipliers[slot];
    final win = (multiplier * _bet).floor();

    onWin(win);

    _isPlaying = false;
    notifyListeners();
  }

  int _slotFromX(double x) {
    final normalized = ((x + 1) / 2).clamp(0.0, 1.0);
    return (normalized * world.config.slots)
        .floor()
        .clamp(0, world.config.slots - 1);
  }
}