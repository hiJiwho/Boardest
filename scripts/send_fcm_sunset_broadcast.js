#!/usr/bin/env node
/**
 * Boardest Sunset FCM Broadcast Script (Firebase Cloud Messaging HTTP v1)
 * Usage:
 *   node scripts/send_fcm_sunset_broadcast.js --dry-run
 *   node scripts/send_fcm_sunset_broadcast.js --send
 *
 * Reads all registered tokens from Firestore collection `fcm_tokens` in project `jiwhosboardest`
 * and sends the official Boardest sunset & Bo-dock transition notification.
 */

const fs = require('fs');
const path = require('path');

const PROJECT_ID = 'jiwhosboardest';
const TITLE = 'Boardest 서비스 종료 및 Bo-dock 전환 안내';
const BODY =
  '보데스트 서비스가 2026년 12월 31일자로 종료됩니다. 2027년 3월 1일 부터는 Bo-dock이라는 새로운 이름으로 찾아올 예정입니다. 자세한건 bdo.web.app/bst-end 참조';
const LINK = 'https://bdo.web.app/bst-end';

function getFirebaseCliToken() {
  const cfgPath = path.join(process.env.HOME || '', '.config', 'configstore', 'firebase-tools.json');
  if (!fs.existsSync(cfgPath)) {
    throw new Error('Firebase CLI config not found. Run `firebase login` first.');
  }
  const cfg = JSON.parse(fs.readFileSync(cfgPath, 'utf8'));
  const accessToken = cfg.tokens && cfg.tokens.access_token;
  if (!accessToken) throw new Error('No Firebase access_token found in configstore.');
  return accessToken;
}

async function listTokens(accessToken) {
  const url = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents/fcm_tokens?pageSize=300`;
  const resp = await fetch(url, {
    headers: { Authorization: `Bearer ${accessToken}` },
  });
  if (!resp.ok) {
    throw new Error(`Failed to list fcm_tokens: HTTP ${resp.status} ${await resp.text()}`);
  }
  const json = await resp.json();
  const docs = json.documents || [];
  return docs
    .map((d) => ({
      schoolId: d.name.split('/').pop(),
      token: d.fields && d.fields.token && d.fields.token.stringValue,
    }))
    .filter((x) => x.token);
}

async function sendOne(accessToken, token) {
  const url = `https://fcm.googleapis.com/v1/projects/${PROJECT_ID}/messages:send`;
  const payload = {
    message: {
      token,
      notification: { title: TITLE, body: BODY },
      data: { url: LINK, type: 'boardest_sunset' },
    },
  };
  const resp = await fetch(url, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(payload),
  });
  return { ok: resp.ok, status: resp.status, text: await resp.text() };
}

async function main() {
  const shouldSend = process.argv.includes('--send');
  const accessToken = getFirebaseCliToken();
  const targets = await listTokens(accessToken);
  console.log(`Found ${targets.length} registered FCM tokens in ${PROJECT_ID}/fcm_tokens.`);
  if (!shouldSend) {
    console.log('[DRY-RUN] Message preview:');
    console.log('  Title:', TITLE);
    console.log('  Body :', BODY);
    console.log('  URL  :', LINK);
    console.log('Run with --send to actually broadcast to all tokens.');
    return;
  }
  let okCount = 0;
  for (const t of targets) {
    const r = await sendOne(accessToken, t.token);
    if (r.ok) okCount++;
    else console.warn(`Failed for ${t.schoolId}: ${r.status} ${r.text}`);
  }
  console.log(`Broadcast complete: ${okCount}/${targets.length} succeeded.`);
}

main().catch((e) => {
  console.error('Error:', e.message);
  process.exit(1);
});
