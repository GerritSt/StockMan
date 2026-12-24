// Design check for docs/architecture/farm-record.md. Not app code.
// Can one list of unchangeable records serve one phone now and two phones later?
import assert from 'node:assert/strict';

// `seen` says which record of every phone this phone already had: {A: 12, B: 4}.
const phone = (device, person) => ({device, person, unsent: [], known: [], n: 0, seen: {}});
const saw = (p, e) => { p.seen[e.device] = Math.max(p.seen[e.device] ?? 0, e.n); };
const write = (p, type, data, on = '2027-01-04') => {
  const e = {id: `${p.device}-${++p.n}`, farm: 'F', device: p.device, n: p.n, seen: {...p.seen}, person: p.person, on, type, data};
  p.unsent.push(e);
  saw(p, e);
  return e;
};
const knew = (e, other) => (e.seen[other.device] ?? 0) >= other.n;
// Every phone sorts records without a number in the same way, and never puts one before a record it knew of.
const size = e => Object.values(e.seen).reduce((a, b) => a + b, 0) + (e.n - (e.seen[e.device] ?? 0));
const sorted = list => list.sort((a, b) => size(a) - size(b) || (a.device < b.device ? -1 : a.device > b.device ? 1 : a.n - b.n));

// The server only checks, numbers and hands out. A repeat changes nothing.
const server = () => ({list: [], ids: new Set()});
const take = (p, known) => {
  p.known = known;
  const ids = new Set(known.map(e => e.id));
  p.unsent = p.unsent.filter(e => !ids.has(e.id));
  known.forEach(e => saw(p, e));
};
const connect = (p, s, {loseReply = false} = {}) => {
  for (const e of p.unsent) if (!s.ids.has(e.id)) { s.ids.add(e.id); s.list.push({...e, order: s.list.length + 1}); }
  if (!loseReply) take(p, [...s.list]);
};
// Two phones close together, without the server. Each also passes on what it got from others.
const nearby = (a, b) => {
  const known = a.known.length > b.known.length ? a.known : b.known;
  const unsent = sorted([...new Map([...a.unsent, ...b.unsent].map(e => [e.id, e])).values()]);
  for (const p of [a, b]) { p.unsent = [...unsent]; take(p, [...known]); unsent.forEach(e => saw(p, e)); }
};

const single = e => ({'group.moved': `camp of ${e.data.group}`, 'cattle.grouped': `group of ${e.data.animal}`, 'cattle.left': `herd ${e.data.animal}`}[e.type]);
// Two phones that did not know of each other's record: keep both, ask a person.
const apart = (a, b) => !knew(a, b) && !knew(b, a);

function fold(events) {
  const s = {cattle: new Map(), camp: new Map(), results: new Map(), ask: [], answers: new Map()}, last = new Map(), byId = new Map();
  const apply = ({type, data: d}) => {
    if (type === 'group.moved') s.camp.set(d.group, d.camp);
    if (type === 'cattle.grouped') s.cattle.get(d.animal).group = d.group;
    if (type === 'cattle.left') s.cattle.get(d.animal).left = d.why;
  };
  for (const e of events) {
    const d = e.data;
    byId.set(e.id, e);
    if (e.type === 'cattle.added') s.cattle.set(d.animal, {tag: d.tag, group: d.group});
    if (e.type === 'session.recorded') {
      const key = `${d.session}/${d.animal}/${d.job}`;
      s.results.set(key, [...(s.results.get(key) ?? []), {id: e.id, value: d.value, person: e.person}]);
    }
    if (e.type === 'session.corrected') for (const list of s.results.values())
      for (const r of list) if (r.id === d.of) (r.was ??= []).push(r.value), r.value = d.value;
    // The first answer counts. A later one stays in the list and changes nothing.
    if (e.type === 'question.answered' && !s.answers.has(d.question)) {
      s.answers.set(d.question, {person: e.person, choice: d.choice});
      apply(byId.get(d.choice));
    }
    const key = single(e);
    if (key) {
      const other = (last.get(key) ?? []).find(x => apart(e, x) && JSON.stringify(x.data) !== JSON.stringify(d));
      if (other) s.ask.push({key, id: [other.id, e.id].sort().join('+'), ids: [other.id, e.id]});
      last.set(key, [...(last.get(key) ?? []), e]);
      apply(e);
    }
  }
  s.ask = s.ask.filter(q => !s.answers.has(q.id));
  return s;
}
const view = p => fold([...p.known, ...p.unsent]);
const flat = p => { const s = view(p); return JSON.stringify([[...s.cattle], [...s.camp], [...s.results], s.ask, [...s.answers]]); };
const same = (a, b, why) => assert.equal(flat(a), flat(b), why);

function start() {
  const s = server(), a = phone('A', 'anna'), b = phone('B', 'ben');
  write(a, 'cattle.added', {animal: 'x', tag: '0017', group: 'G1'});
  write(a, 'cattle.added', {animal: 'y', tag: '17', group: 'G1'});
  write(a, 'group.moved', {group: 'G1', camp: 'Dam'});
  connect(a, s); connect(b, s);
  return {s, a, b};
}
function story(order, lost) {
  const {s, a, b} = start();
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
for (const order of ['AB', 'BA']) for (const lost of [false, true]) for (const first of ['A', 'B']) {
  const {a, b, s} = story(order, lost);
  assert.equal(s.list.length, 9, 'nothing lost or doubled');
  same(a, b, 'both phones agree');
  const v = view(a), q = v.ask[0];
  assert.equal(v.results.get('S/x/weigh')[0].value, 348500);
  assert.deepEqual(v.results.get('S/x/weigh')[0].was, [34850]);
  assert.deepEqual(v.ask.map(q => q.key), ['camp of G1'], 'two camps at once must be asked');
  // Both people answer without signal, and differently. The first to reach the server counts.
  const pick = camp => q.ids.find(id => s.list.find(e => e.id === id).data.camp === camp);
  write(a, 'question.answered', {question: q.id, choice: pick('Hill')});
  write(b, 'question.answered', {question: q.id, choice: pick('River')});
  const [one, two] = first === 'A' ? [a, b] : [b, a];
  connect(one, s); connect(two, s); connect(one, s);
  same(a, b, 'one answer on both phones');
  assert.deepEqual([view(a).ask.length, view(a).camp.get('G1')], [0, first === 'A' ? 'Hill' : 'River']);
}
// Without `seen` the same two moves cannot be told from two moves in a row.
{
  const {s, a, b} = start();
  write(a, 'group.moved', {group: 'G1', camp: 'Hill'}); connect(a, s); connect(b, s);
  write(b, 'group.moved', {group: 'G1', camp: 'River'}); connect(b, s); connect(a, s);
  assert.equal(view(a).ask.length, 0, 'one after the other is no question');
}
console.log('Two phones agree in both orders, also after lost replies. One question asked, none invented. Two answers: the first counts.');

// Two phones in one session, close together and without signal.
for (const order of ['AB', 'BA']) for (const lostPhone of [false, true]) {
  const {s, a, b} = start();
  nearby(a, b);
  const w = write(a, 'session.recorded', {session: 'S', animal: 'x', job: 'weigh', value: 34850});
  nearby(a, b);
  write(b, 'session.corrected', {of: w.id, value: 348500}); // the other person sees and corrects it
  nearby(a, b);
  write(a, 'group.moved', {group: 'G1', camp: 'Hill'}); nearby(a, b);
  write(b, 'group.moved', {group: 'G1', camp: 'River'}); nearby(b, a);
  same(a, b, 'close together, both show the same');
  assert.deepEqual([view(a).ask.length, view(a).camp.get('G1')], [0, 'River'], 'they knew of each other, so no question');
  // They walk apart. Now nobody can know, so it must be asked after all.
  write(a, 'cattle.grouped', {animal: 'y', group: 'G2'});
  write(b, 'cattle.grouped', {animal: 'y', group: 'G3'});
  if (lostPhone) { // A never comes back. B still delivers all that A had shared.
    connect(b, s);
    assert.equal(view(b).results.get('S/x/weigh')[0].value, 348500, 'work of the lost phone is kept');
    assert.equal(s.list.length, 8);
    continue;
  }
  for (const who of order) connect(who === 'A' ? a : b, s);
  connect(a, s); connect(b, s);
  assert.equal(s.list.length, 9, 'passed on twice, kept once');
  same(a, b, 'still the same after signal returns');
  assert.deepEqual(view(a).ask.map(q => q.key), ['group of y']);
}
console.log('Close together without signal, two phones stay the same and nothing is asked. Apart, one real question. A lost phone loses only what it had not shared.');

for (const [cattle, years] of [[100, 5], [1000, 5], [1000, 10]]) {
  const p = phone('A', 'anna');
  for (let i = 0; i < cattle; i++) write(p, 'cattle.added', {animal: crypto.randomUUID(), tag: String(i), group: `G${i % 6}`});
  const ids = p.unsent.map(e => e.data.animal);
  for (let r = 0; r < years * 20; r++) for (const animal of ids) write(p, 'session.recorded', {session: `S${r}`, animal, job: 'weigh', value: 350000 + r});
  const text = p.unsent.map(e => JSON.stringify({...e, at: '2027-01-04T06:12:33.123Z', v: 1})).join('\n');
  const t = performance.now();
  fold(text.split('\n').map(x => JSON.parse(x)));
  console.log(`${cattle} cattle, ${years} years, 20 results each a year: ${p.unsent.length} records, ${(text.length / 1e6).toFixed(1)} MB, opened in ${Math.round(performance.now() - t)} ms on this computer`);
}
