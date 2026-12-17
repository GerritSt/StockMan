// Small response helpers shared by every route.
export const json = (data, status = 200) =>
  new Response(JSON.stringify(data), { status, headers: { "content-type": "application/json", "cache-control": "no-store" } });
export const text = (body, status = 200, type = "text/plain; charset=utf-8", extra = {}) =>
  new Response(body, { status, headers: { "content-type": type, ...extra } });
export const clip = (v, n) => String(v ?? "").slice(0, n);
