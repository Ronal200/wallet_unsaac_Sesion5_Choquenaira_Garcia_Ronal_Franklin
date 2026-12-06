const projectId = "wallet-unsaac";
const baseUrl = `http://127.0.0.1:8080/v1/projects/${projectId}/databases/(default)/documents`;

function fakeToken(uid) {
  const b64 = (obj) => Buffer.from(JSON.stringify(obj)).toString("base64url");
  return `${b64({ alg: "none", typ: "JWT" })}.${b64({
    user_id: uid,
    sub: uid,
    aud: projectId,
    iss: `https://securetoken.google.com/${projectId}`,
    iat: Math.floor(Date.now() / 1000),
    exp: Math.floor(Date.now() / 1000) + 3600,
  })}.`;
}

async function run() {
  // 1. Usuario A lee lo suyo -> PERMITIDO
  await fetch(`${baseUrl}/users/UID_A/transactions/tx-1`, {
    headers: { Authorization: `Bearer ${fakeToken("UID_A")}` },
  });

  // 2. Usuario B intenta leer lo de A -> DENEGADO
  await fetch(`${baseUrl}/users/UID_A/transactions/tx-1`, {
    headers: { Authorization: `Bearer ${fakeToken("UID_B")}` },
  });

  // 3. Usuario A intenta guardar monto -5 -> DENEGADO
  await fetch(`${baseUrl}/users/UID_A/transactions?documentId=tx-9`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${fakeToken("UID_A")}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      fields: {
        title: { stringValue: "Prueba" },
        category: { stringValue: "Test" },
        amount: { doubleValue: -5 },
        type: { stringValue: "expense" },
        date: { timestampValue: "2026-11-02T00:00:00Z" },
      },
    }),
  });

  // 4. Usuario A borra lo suyo -> PERMITIDO
  await fetch(`${baseUrl}/users/UID_A/transactions/tx-1`, {
    method: "DELETE",
    headers: { Authorization: `Bearer ${fakeToken("UID_A")}` },
  });

  console.log("¡Listo! Mira tu navegador.");
}

run();
