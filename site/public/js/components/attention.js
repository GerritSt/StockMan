// Section "Needs your attention": only what this person still has to do (worked out by the server, see src/hub/state.js).
import { esc } from "../lib/dom.js";

const progress = it => {
  const you = it.kind === "form" ? (it.mine.answered ? `You've answered ${it.mine.answered} of ${it.total}. Your answers are saved; carry on when you can.` : "") : "";
  const team = (it.team || []).map(t => `<span>${esc(t.name)} · ${t.finished ? "sent ✓" : `${t.answered} of ${it.total}`}</span>`).join("");
  return you || team ? `<div class="who">${you ? `<b style="width:100%;font-size:14px">${esc(you)}</b>` : ""}${team}</div>` : "";
};

export const attentionCards = items =>
  `<div class="att">${items.map(it => `<div class="card turn"><h3>${esc(it.title)}</h3>${it.text ? `<p class="lead">${esc(it.text)}</p>` : ""}` +
    (it.link && it.button ? `<a class="btn" href="${esc(it.link)}">${esc(it.button)}</a>` : "") + progress(it) + `</div>`).join("")}</div>`;
