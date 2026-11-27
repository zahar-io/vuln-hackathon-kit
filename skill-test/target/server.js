// Tiny invoice service (deliberately buggy test target for T2023)
const http = require('http');
const fs = require('fs');
const path = require('path');
const url = require('url');

const SESSIONS = { 'tok-alice': 'alice', 'tok-bob': 'bob' };
const INVOICES = {
  1: { owner: 'alice', amount: 120, note: 'Alice consulting' },
  2: { owner: 'bob', amount: 999, note: 'Bob secret project' },
};
const FILES_DIR = path.join(__dirname, 'files');

function user(req) {
  const t = (req.headers['authorization'] || '').replace('Bearer ', '');
  return SESSIONS[t];
}

http.createServer(async (req, res) => {
  const u = url.parse(req.url, true);
  const who = user(req);
  if (!who) { res.writeHead(401); return res.end('login'); }

  if (u.pathname === '/invoice') {
    const inv = INVOICES[u.query.id];
    if (!inv) { res.writeHead(404); return res.end(); }
    return res.end(JSON.stringify(inv));
  }

  if (u.pathname === '/download') {
    const p = path.join(FILES_DIR, u.query.name || '');
    return fs.createReadStream(p).on('error', () => res.end('nope')).pipe(res);
  }

  if (u.pathname === '/safe-download') {
    const name = path.basename(u.query.name || '');
    const p = path.join(FILES_DIR, name);
    return fs.createReadStream(p).on('error', () => res.end('nope')).pipe(res);
  }

  if (u.pathname === '/preview') {
    const r = await fetch(u.query.link);
    return res.end((await r.text()).slice(0, 500));
  }

  res.writeHead(404); res.end();
}).listen(3000);
