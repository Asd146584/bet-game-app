import * as admin from 'firebase-admin';

export function requireAuth(context: any) {
  if (!context.auth) {
    throw new Error('Unauthorized');
  }
  return context.auth.uid;
}
