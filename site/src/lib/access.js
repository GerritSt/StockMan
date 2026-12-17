// Who is asking. With ACCESS_TEAM and ACCESS_AUD set, every request must carry a valid Cloudflare Access
// token, and the person is its email. The token is checked here because ctx.access does not reach a Worker
// that has static assets. OWNERS (comma-separated emails) see every answer and the owner's view of the hub.
const b64u = s => Uint8Array.from(atob(s.replace(/-/g, "+").replace(/_/g, "/").padEnd(Math.ceil(s.length / 4) * 4, "=")), c => c.charCodeAt(0));
const part = s => JSON.parse(new TextDecoder().decode(b64u(s)));
let keys = null, keysAt = 0;

export async function accessEmail(req, env, fetchImpl = fetch) {
  const t = req.headers.get("cf-access-jwt-assertion") || "";
  const [h, p, sig] = t.split(".");
  if (!sig) return null;
  try {
    const head = part(h), body = part(p);
    let jwk = keys && keys.find(k => k.kid === head.kid);
    if (!jwk && Date.now() - keysAt > 60e3) {
      keys = (await (await fetchImpl(`https://${env.ACCESS_TEAM}/cdn-cgi/access/certs`)).json()).keys || [];
      keysAt = Date.now();
      jwk = keys.find(k => k.kid === head.kid);
    }
    if (!jwk) return null;
    const key = await crypto.subtle.importKey("jwk", jwk, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["verify"]);
    const ok = await crypto.subtle.verify("RSASSA-PKCS1-v1_5", key, b64u(sig), new TextEncoder().encode(h + "." + p));
    const aud = [].concat(body.aud || []);
    if (!ok || !aud.includes(env.ACCESS_AUD) || body.iss !== `https://${env.ACCESS_TEAM}` || !(body.exp * 1000 > Date.now()) || !body.email) return null;
    return String(body.email).toLowerCase();
  } catch { return null; }
}

// Work viewers: the owners, plus anyone in WORK_VIEWERS (comma-separated emails).
export const workViewers = env => [...owners(env), ...String(env.WORK_VIEWERS || "").toLowerCase().split(",").map(s => s.trim()).filter(Boolean)];

export const owners = env => String(env.OWNERS || "").toLowerCase().split(",").map(s => s.trim()).filter(Boolean);

// { guarded, email, owner }. Unguarded (local dev without Access) has no email and no owner.
export async function viewerOf(req, env, fetchImpl) {
  const guarded = !!(env.ACCESS_TEAM && env.ACCESS_AUD);
  const email = guarded ? await accessEmail(req, env, fetchImpl) : null;
  // worker: an owner or work viewer (sees hours, estimates and tokens). Without sign-in (local dev) yes, so pages can be checked.
  return { guarded, email, owner: !!email && owners(env).includes(email), worker: guarded ? !!email && workViewers(env).includes(email) : true };
}

export const resetKeyCache = () => { keys = null; keysAt = 0; };
