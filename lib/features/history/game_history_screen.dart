import 'package:flutter/material.dart';

import '../../services/game_history_service.dart';
import '../../core/models/game_history_item.dart';

class GameHistoryScreen extends StatelessWidget {
  const GameHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1115),
        elevation: 0,
        title: const Text(
          'Game History',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: StreamBuilder<List<GameHistoryItem>>(
        stream: GameHistoryService().historyStream(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00E701)),
            );
          }

          final items = snapshot.data!;

          if (items.isEmpty) {
            return const Center(
              child: Text(
                'No games yet 🎮',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final g = items[i];
              final isWin = g.win > g.bet;

              return _HistoryCard(
                item: g,
                isWin: isWin,
              );
            },
          );
        },
      ),
    );
  }
}

/// 🧾 HISTORY CARD
class _HistoryCard extends StatelessWidget {
  final GameHistoryItem item;
  final bool isWin;

  const _HistoryCard({
    required this.item,
    required this.isWin,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = isWin
        ? const Color(0xFF00E701) // green
        : const Color(0xFFE53935); // red

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        /// 👈 ШАГ 8: переход обратно в игру
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1E23),
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(
              color: accentColor,
              width: 4,
            ),
          ),
        ),
        child: Row(
          children: [
            /// 🎮 GAME ICON
            _GameIcon(game: item.game),

            const SizedBox(width: 16),

            /// 📊 INFO
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.game.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bet ${item.bet} → Win ${item.win}',
                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            /// 📈 RESULT
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  isWin ? '+${item.win - item.bet}' : '-${item.bet}',
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(item.createdAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white38,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 🎲 GAME ICON
class _GameIcon extends StatelessWidget {
  final String game;

  const _GameIcon({required this.game});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;

    switch (game) {
      case 'dice':
        icon = Icons.casino;
        color = Colors.blueAccent;
        break;
      case 'crash':
        icon = Icons.trending_up;
        color = Colors.orangeAccent;
        break;
      case 'plinko':
        icon = Icons.scatter_plot;
        color = Colors.purpleAccent;
        break;
      default:
        icon = Icons.videogame_asset;
        color = Colors.grey;
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color),
    );
  }
}

/// 🕒 DATE FORMAT
String _formatDate(DateTime date) {
  final d = date.toLocal();
  return '${d.day.toString().padLeft(2, '0')}.'
      '${d.month.toString().padLeft(2, '0')} '
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';
}
