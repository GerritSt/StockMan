// Content shipped as static files: hub.json (the hub's words and plan), forms/<slug>.json, content/index.json (shared docs).
const getJson = async (env, base, path) => {
  const r = await env.ASSETS.fetch(new URL(path, base));
  return r.ok ? r.json().catch(() => null) : null;
};
export const validSlug = s => /^[a-z0-9-]{1,60}$/.test(s || "");
export const loadHub = (env, base) => getJson(env, base, "/hub.json");
export const loadForm = (env, base, slug) => (validSlug(slug) ? getJson(env, base, `/forms/${slug}.json`) : null);
export const loadDocs = async (env, base) => (await getJson(env, base, "/content/index.json")) || [];
export const questionsOf = form => form.sections.flatMap(s => s.questions);
