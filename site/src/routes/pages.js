// Every page is the one app (public/index.html); it shows the page the address names. Paths that name nothing 404.
import { text } from "../lib/http.js";
import { loadForm } from "../lib/content.js";

export async function page(req, env, url) {
  const app = () => env.ASSETS.fetch(new URL("/", url));
  if (/^\/docs(\/[a-z0-9-]+)?\/?$/.test(url.pathname) || /^\/work\/?$/.test(url.pathname)) return app();
  const slug = url.pathname.replace(/^\/+|\/+$/g, "").toLowerCase();
  if (await loadForm(env, url, slug)) return app();
  return text("Not found", 404);
}
