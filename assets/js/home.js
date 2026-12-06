// Home page, "À découvrir" section: a new random draw on every visit.
// The page ships with a draw made at build time (works without JS); this script
// fetches /articles.json, then picks 4 top-level categories at random and one
// random article in each. The "Autre sélection" button redraws without reloading.
// The card template below must match _includes/home/article_card.html.
(() => {
  const list = document.getElementById("home-random");
  const button = document.getElementById("home-reroll");
  if (!list || !button) return;

  const NB = 4;
  // "YYYY-MM-DD" parses as UTC midnight: format in UTC too, or visitors west of UTC see the day before
  const fmt = new Intl.DateTimeFormat("fr-FR", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" });
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);
  const pick = arr => arr[Math.floor(Math.random() * arr.length)];

  // Fisher-Yates, then keep the first n
  const sample = (arr, n) => {
    const a = arr.slice();
    for (let i = a.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [a[i], a[j]] = [a[j], a[i]];
    }
    return a.slice(0, n);
  };

  const card = a => `
    <li class="home-card">
      <img src="${esc(a.i)}" alt="" width="112" height="80" loading="lazy" decoding="async">
      <div>
        <h3><a href="${esc(a.u)}">${esc(a.t)}</a></h3>
        <div class="home-meta">
          <span class="home-crumbs">${a.c.map((t, k) => `<a href="${esc(a.cu[k])}">${esc(t)}</a>`).join('<span class="home-sep">›</span>')}</span>
          ${a.m ? `<time datetime="${a.m}">${fmt.format(new Date(a.m))}</time>` : ""}
          <span class="home-lang">${a.l}</span>
        </div>
        ${a.d ? `<p class="home-desc">${esc(a.d)}</p>` : ""}
      </div>
    </li>`;

  fetch(list.dataset.src)
    .then(r => (r.ok ? r.json() : Promise.reject(r.status)))
    .then(articles => {
      // Group by top-level category, so a large category does not crowd out the others
      const byCat = {};
      for (const a of articles) (byCat[a.c[0]] ||= []).push(a);
      const draw = () => {
        list.innerHTML = sample(Object.keys(byCat), NB).map(c => card(pick(byCat[c]))).join("");
      };
      draw();
      button.hidden = false;
      button.addEventListener("click", draw);
    })
    .catch(() => { /* keep the build-time draw */ });
})();
