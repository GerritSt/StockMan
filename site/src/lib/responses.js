// The responses table: one row per person per questionnaire. `sent` is when they first pressed Send.
const SCHEMA = "CREATE TABLE IF NOT EXISTS responses (form TEXT NOT NULL, id TEXT NOT NULL, name TEXT NOT NULL, role TEXT, answers TEXT NOT NULL DEFAULT '{}', finished INTEGER NOT NULL DEFAULT 0, updated TEXT NOT NULL, sent TEXT, PRIMARY KEY (form, id))";
// No schema check on every cold start (each is a round trip to the database in London): run the query, and only
// when the table or a column is missing, create or migrate it and run the query again.
export async function migrate(env) {
  await env.DB.prepare(SCHEMA).run();
  await env.DB.prepare("ALTER TABLE responses ADD COLUMN sent TEXT").run().catch(() => {}); // already there: fine
}
async function withSchema(env, fn) {
  try { return await fn(); } catch (e) {
    if (!/no such (table|column)|has no column/i.test(String(e && e.message))) throw e;
    await migrate(env);
    return fn();
  }
}
export const answeredCount = answers => Object.values(answers || {}).filter(v => String(v).trim()).length;

const COLS = "form,id,name,role,answers,finished,updated,sent";
const toRow = r => {
  const answers = JSON.parse(r.answers || "{}");
  return { id: r.id, email: r.id.includes("@") ? r.id : null, name: r.name, role: r.role || "", answers, answered: answeredCount(answers), finished: !!r.finished, updated: r.updated, sent: r.sent || null };
};

export async function listResponses(env, form) {
  const { results } = await withSchema(env, () => env.DB.prepare(`SELECT ${COLS} FROM responses WHERE form=? ORDER BY updated`).bind(form).all());
  return results.map(toRow);
}

// Every questionnaire's answers in one query (one round trip), as { slug: rows }.
export async function listAllResponses(env, forms) {
  const out = Object.fromEntries(forms.map(f => [f, []]));
  if (!forms.length) return out;
  const { results } = await withSchema(env, () => env.DB.prepare(`SELECT ${COLS} FROM responses WHERE form IN (${forms.map(() => "?").join(",")}) ORDER BY updated`).bind(...forms).all());
  for (const r of results) out[r.form].push(toRow(r));
  return out;
}

export async function saveResponse(env, form, { id, name, role, answers, finished }, now = new Date().toISOString()) {
  await withSchema(env, () => env.DB.prepare(
    "INSERT INTO responses (form,id,name,role,answers,finished,updated,sent) VALUES (?,?,?,?,?,?,?,?) " +
    "ON CONFLICT(form,id) DO UPDATE SET name=excluded.name, role=excluded.role, answers=excluded.answers, finished=excluded.finished, updated=excluded.updated, " +
    "sent=COALESCE(responses.sent, excluded.sent)"
  ).bind(form, id, name, role, JSON.stringify(answers), finished ? 1 : 0, now, finished ? now : null).run());
  return now;
}
