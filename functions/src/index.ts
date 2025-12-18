import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { playPlinko } from './plinko/plinkoPlay';
import { requireAuth } from './utils/auth';

admin.initializeApp();

export const plinkoPlay = functions.https.onCall(
  async (data, context) => {
    const uid = requireAuth(context);

    const bet: number = data.bet;
    const balls: number = data.balls;
    const risk = data.risk;

    if (bet <= 0 || balls <= 0) {
      throw new Error('Invalid bet or balls');
    }

    const userRef = admin.firestore().doc(`users/${uid}`);

    return await admin.firestore().runTransaction(async tx => {
      const snap = await tx.get(userRef);
      const coins = snap.data()?.coins ?? 0;

      const totalBet = bet * balls;
      if (coins < totalBet) {
        throw new Error('Not enough coins');
      }

      tx.update(userRef, { coins: coins - totalBet });

      const results = [];
      let totalWin = 0;

      for (let i = 0; i < balls; i++) {
        const result = playPlinko(bet, risk);
        results.push(result);
        totalWin += result.win;
      }

      if (totalWin > 0) {
        tx.update(userRef, {
          coins: coins - totalBet + totalWin,
        });
      }

      return {
        results,
        totalWin,
      };
    });
  }
);
