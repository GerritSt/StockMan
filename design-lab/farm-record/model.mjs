// Design check for docs/architecture/farm-record.md. Not app code.
// Can one list of unchangeable records serve one phone now and two phones later?
import assert from 'node:assert/strict';

const phone = (device, person) => ({device, person, own: [], known: [], n: 0, seen: 0});
const write = (p, type, data, on = '2027-01-04') => {
  const e = {id: `${p.device}-${++p.n}`, farm: 'F', device: p.device, n: p.n, seen: p.seen, person: p.person, on, type, data};
  p.own.push(e);
  return e;
};

// The server only checks, numbers and hands out. A repeat changes nothing.
const server = () => ({list: [], ids: new Set()});
const connect = (p, s, {loseReply = false} = {}) => {
  for (const e of p.own) if (!s.ids.has(e.id)) { s.ids.add(e.id); s.list.push({...e, order: s.list.length + 1}); }
  if (loseReply) return;
  p.known = [...s.list];
  p.seen = s.list.length;
  p.own = p.own.filter(e => !s.ids.has(e.id));
};

const single = e => ({'group.moved': `camp of ${e.data.group}`, 'cattle.grouped': `group of ${e.data.animal}`, 'cattle.left': `herd ${e.data.animal}`}[e.type]);
// Two phones that did not know of each other's record: keep both, ask a person.
const apart = (a, b) => a.device !== b.device && a.order > b.seen && b.order > a.seen;

function fold(events) {
  const s = {cattle: new Map(), camp: new Map(), results: new Map(), ask: [], done: new Set()}, last = new Map();
  for (const e of events) {
    const d = e.data;
    if (e.type === 'cattle.added') s.cattle.set(d.animal, {tag: d.tag, group: d.group});
    if (e.type === 'session.recorded') {
      const key = `${d.session}/${d.animal}/${d.job}`;
      s.results.set(key, [...(s.results.get(key) ?? []), {id: e.id, value: d.value, person: e.person}]);
    }
    if (e.type === 'session.corrected') for (const list of s.results.values())
      for (const r of list) if (r.id === d.of) (r.was ??= []).push(r.value), r.value = d.value;
    if (e.type === 'question.answered') s.done.add(d.key);
    const key = single(e);
    if (key) {
      const other = (last.get(key) ?? []).find(x => apart(e, x) && JSON.stringify(x.data) !== JSON.stringify(d));
      if (other) s.ask.push({key, ids: [other.id, e.id]});
      last.set(key, [...(last.get(key) ?? []), e]);
      if (e.type === 'group.moved') s.camp.set(d.group, d.camp);
      if (e.type === 'cattle.grouped') s.cattle.get(d.animal).group = d.group;
      if (e.type === 'cattle.left') s.cattle.get(d.animal).left = d.why;
    }
  }
  s.ask = s.ask.filter(q => !s.done.has(q.key));
  return s;
}
const view = p => fold([...p.known, ...p.own]);
const flat = s => JSON.stringify([[...s.cattle], [...s.camp], [...s.results], s.ask]);

function story(order, lost) {
  const s = server(), a = phone('A', 'anna'), b = phone('B', 'ben');
  write(a, 'cattle.added', {animal: 'x', tag: '0017', group: 'G1'});
  write(a, 'cattle.added', {animal: 'y', tag: '17', group: 'G1'});
  write(a, 'group.moved', {group: 'G1', camp: 'Dam'});
  connect(a, s); connect(b, s);
  const w = write(a, 'session.recorded', {session: 'S', animal: 'x', job: 'weigh', value: 34850});
  write(a, 'session.corrected', {of: w.id, value: 348500});
  write(a, 'group.moved', {group: 'G1', camp: 'Hill'});
  write(b, 'group.moved', {group: 'G1', camp: 'River'});
  write(b, 'session.recorded', {session: 'T', animal: 'y', job: 'vaccinate', value: true});
  write(b, 'cattle.grouped', {animal: 'y', group: 'G2'});
  for (const who of order) {
    const p = who === 'A' ? a : b;
    if (lost) connect(p, s, {loseReply: true});
    connect(p, s);
  }
  connect(a, s); connect(b, s); connect(a, s);
  return {a, b, s};
}
for (const order of ['AB', 'BA']) for (const lost of [false, true]) {
  const {a, b, s} = story(order, lost);
  assert.equal(s.list.length, 9, 'nothing lost or doubled');
  assert.equal(flat(view(a)), flat(view(b)), 'both phones agree');
  const v = view(a);
  assert.equal(v.results.get('S/x/weigh')[0].value, 348500);
  assert.deepEqual(v.results.get('S/x/weigh')[0].was, [34850]);
  assert.deepEqual(v.ask.map(q => q.key), ['camp of G1'], 'two camps at once must be asked');
  write(b, 'question.answered', {key: 'camp of G1'}); write(b, 'group.moved', {group: 'G1', camp: 'Hill'});
  connect(b, s); connect(a, s);
  assert.deepEqual([view(a).ask.length, view(a).camp.get('G1')], [0, 'Hill']);
}
// Without the "seen" number the same two moves cannot be told from two moves in a row.
{
  const s = server(), a = phone('A', 'anna'), b = phone('B', 'ben');
  write(a, 'group.moved', {group: 'G1', camp: 'Hill'}); connect(a, s); connect(b, s);
  write(b, 'group.moved', {group: 'G1', camp: 'River'}); connect(b, s); connect(a, s);
  assert.equal(view(a).ask.length, 0, 'one after the other is no question');
}
console.log('Two phones agree in both orders, also after lost replies. One question asked, none invented.');

for (const [cattle, years] of [[100, 5], [1000, 5], [1000, 10]]) {
  const p = phone('A', 'anna');
  for (let i = 0; i < cattle; i++) write(p, 'cattle.added', {animal: crypto.randomUUID(), tag: String(i), group: `G${i % 6}`});
  const ids = p.own.map(e => e.data.animal);
  for (let r = 0; r < years * 20; r++) for (const animal of ids) write(p, 'session.recorded', {session: `S${r}`, animal, job: 'weigh', value: 350000 + r});
  const text = p.own.map(e => JSON.stringify({...e, at: '2027-01-04T06:12:33.123Z', v: 1})).join('\n');
  const t = performance.now();
  fold(text.split('\n').map(x => JSON.parse(x)));
  console.log(`${cattle} cattle, ${years} years, 20 results each a year: ${p.own.length} records, ${(text.length / 1e6).toFixed(1)} MB, opened in ${Math.round(performance.now() - t)} ms on this computer`);
}
