// A fixed hub.json and questionnaire for the API tests, so the core tests pass in every project whatever its own
// hub.json and forms say (they are served in place of public/hub.json, public/forms/vision.json and public/content/index.json).
export const hubJson = {
  updated: "2026-12-13", project: { name: "Test app", mark: "T", owner: "Gerrit" },
  hero: { heading: "Test" }, stages: [{ name: "Vision", status: "now" }],
  attention: [{ id: "vision-questions", kind: "form", form: "vision", title: "Answer", text: "t", button: "Go" }],
  forms: [{ slug: "vision", title: "Vision questions" }],
};
export const visionForm = { title: "Vision questions", welcome: { heading: "h", text: "t" }, sections: [{ title: "Goal", questions: [{ id: "goal", text: "Goal?" }, { id: "users", text: "Users?" }] }] };
export const docsIndex = [{ slug: "example", title: "Example", summary: "s", group: "Research", updated: "2026-12-13", html: "<p>Example</p>" }];
export const assets = { "/hub.json": hubJson, "/forms/vision.json": visionForm, "/content/index.json": docsIndex };
