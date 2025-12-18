import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';

class CrashScreen extends StatefulWidget {
  const CrashScreen({super.key});

  @override
  State<CrashScreen> createState() => _CrashScreenState();
}

class _CrashScreenState extends State<CrashScreen> {
  final service = FirestoreService();
  final bets = [1, 2, 5, 10, 25, 50, 100, 1000, 2000, 5000, 10000];

  int betIndex = 0;
  bool isPlaying = false;
  double multiplier = 0;
  double crashPoint = 0;
  Timer? timer;

  int get bet => bets[betIndex];

  void startGame(int coins) async {
    if (coins < bet) {
      _noMoney();
      return;
    }

    await service.addCoins(-bet);

    setState(() {
      isPlaying = true;
      multiplier = 0;
      crashPoint = 1 + pow(Random().nextDouble(), 2) * 10;
    });

    timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      setState(() {
        multiplier += 0.05;
        if (multiplier >= crashPoint) crash();
      });
    });
  }

  void crash() {
    timer?.cancel();
    setState(() {
      isPlaying = false;
      multiplier = 0;
    });
  }

  Future<void> cashout() async {
    timer?.cancel();
    final win = (bet * multiplier).floor();
    await service.addCoins(win);
    setState(() {
      isPlaying = false;
      multiplier = 0;
    });
  }

  void _noMoney() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Not enough coins', textAlign: TextAlign.center),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(top: 20, left: 20, right: 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crash 🚀'),
        actions: [
          StreamBuilder<int>(
            stream: service.coinsStream(),
            builder: (_, snap) {
              final coins = snap.data ?? 0;
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    const Icon(Icons.monetization_on),
                    const SizedBox(width: 4),
                    Text('$coins'),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: StreamBuilder<int>(
        stream: service.coinsStream(),
        builder: (_, snap) {
          final coins = snap.data ?? 0;

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${multiplier.toStringAsFixed(2)}x',
                style: TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: isPlaying ? Colors.green : Colors.black,
                ),
              ),
              const SizedBox(height: 40),
              if (!isPlaying)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: betIndex > 0
                          ? () => setState(() => betIndex--)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Text('$bet',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    IconButton(
                      onPressed: betIndex < bets.length - 1
                          ? () => setState(() => betIndex++)
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () => startGame(coins),
                      child: const Text('PLAY'),
                    ),
                  ],
                )
              else
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green),
                  onPressed: cashout,
                  child: const Text('CASHOUT'),
                ),
            ],
          );
        },
      ),
    );
  }
}
