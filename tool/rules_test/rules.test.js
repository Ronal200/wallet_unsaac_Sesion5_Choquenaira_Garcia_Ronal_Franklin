const fs = require('node:fs');
const path = require('node:path');
const { before, after, beforeEach, describe, it } = require('node:test');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const firebase = require('firebase/compat/app');
require('firebase/compat/firestore');

const Timestamp = firebase.firestore.Timestamp;
let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'wallet-unsaac',
    firestore: {
      rules: fs.readFileSync(path.join(__dirname, '../../firestore.rules'), 'utf8'),
    },
  });
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
});

function validDoc(uid) {
  return {
    title: 'Sueldo',
    category: 'Trabajo',
    amount: 1200,
    type: 'income',
    date: Timestamp.fromDate(new Date('2026-11-02T00:00:00Z')),
    createdAt: Timestamp.now(),
    updatedAt: Timestamp.now(),
    createdBy: uid,
  };
}

async function seed(uid, id = 'tx-001') {
  await env.withSecurityRulesDisabled(async (context) => {
    await context.firestore().doc(`users/${uid}/transactions/${id}`).set(validDoc(uid));
  });
}

describe('aislamiento por usuario', () => {
  it('A lee su colección', async () => {
    await seed('userA');
    const db = env.authenticatedContext('userA').firestore();
    await assertSucceeds(db.collection('users/userA/transactions').get());
  });

  it('B no lee la colección de A', async () => {
    await seed('userA');
    const db = env.authenticatedContext('userB').firestore();
    await assertFails(db.collection('users/userA/transactions').get());
  });

  it('A no lee la colección de B', async () => {
    await seed('userB');
    const db = env.authenticatedContext('userA').firestore();
    await assertFails(db.collection('users/userB/transactions').get());
  });

  it('un usuario sin sesión no lee nada', async () => {
    await seed('userA');
    const db = env.unauthenticatedContext().firestore();
    await assertFails(db.collection('users/userA/transactions').get());
  });

  it('B no escribe en la colección de A', async () => {
    const db = env.authenticatedContext('userB').firestore();
    await assertFails(db.doc('users/userA/transactions/tx-9').set(validDoc('userB')));
  });
});

describe('validación de datos', () => {
  it('acepta un documento válido', async () => {
    const db = env.authenticatedContext('userA').firestore();
    await assertSucceeds(db.doc('users/userA/transactions/tx-2').set(validDoc('userA')));
  });

  it('rechaza monto negativo', async () => {
    const db = env.authenticatedContext('userA').firestore();
    const data = { ...validDoc('userA'), amount: -5 };
    await assertFails(db.doc('users/userA/transactions/tx-3').set(data));
  });

  it('rechaza tipo inválido', async () => {
    const db = env.authenticatedContext('userA').firestore();
    const data = { ...validDoc('userA'), type: 'transfer' };
    await assertFails(db.doc('users/userA/transactions/tx-4').set(data));
  });

  it('rechaza campos extra', async () => {
    const db = env.authenticatedContext('userA').firestore();
    const data = { ...validDoc('userA'), extra: 'x' };
    await assertFails(db.doc('users/userA/transactions/tx-5').set(data));
  });

  it('rechaza createdBy falsificado', async () => {
    const db = env.authenticatedContext('userA').firestore();
    const data = { ...validDoc('userA'), createdBy: 'userB' };
    await assertFails(db.doc('users/userA/transactions/tx-6').set(data));
  });
});

describe('auditoría y borrado', () => {
  it('no permite cambiar createdBy', async () => {
    await seed('userA');
    const db = env.authenticatedContext('userA').firestore();
    await assertFails(db.doc('users/userA/transactions/tx-001').update({ createdBy: 'userB' }));
  });

  it('no permite cambiar createdAt', async () => {
    await seed('userA');
    const db = env.authenticatedContext('userA').firestore();
    await assertFails(
      db.doc('users/userA/transactions/tx-001').update({ createdAt: Timestamp.fromDate(new Date('2020-01-01')) }),
    );
  });

  it('A elimina su movimiento', async () => {
    await seed('userA');
    const db = env.authenticatedContext('userA').firestore();
    await assertSucceeds(db.doc('users/userA/transactions/tx-001').delete());
  });

  it('B no elimina el movimiento de A', async () => {
    await seed('userA');
    const db = env.authenticatedContext('userB').firestore();
    await assertFails(db.doc('users/userA/transactions/tx-001').delete());
  });
});
