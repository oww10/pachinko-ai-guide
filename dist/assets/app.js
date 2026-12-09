const DATA_SOURCES = [
  { category: "pachinko", root: "./data/pachinko" },
  { category: "slot", root: "./data/slots" }
];
const accents = ["var(--accent-text)"];
const AI_CONFIG = window.PACHI_AI_CONFIG || { mode: "mock", endpoint: "" };
// 파칭코 확률 구간: 분모가 min 이상 max 미만. 당첨 확률이 있으면 그 값, 없으면 기본 확률.
const ODDS_RANGES = [
  { id: "all", label: "전체", min: 0, max: Infinity },
  { id: "amadeji", label: "아마데지", min: 0, max: 120 },
  { id: "light-middle", label: "라이트미들", min: 120, max: 290 },
  { id: "middle", label: "미들", min: 290, max: 349 },
  { id: "max", label: "MAX", min: 349, max: Infinity }
];
// 슬롯 필터 두 줄: 순증(매/G, 일반 AT·보너스 기준)과 코인 단가(엔). min 이상 max 미만.
const SLOT_FILTERS = [
  {
    key: "net",
    title: "순증",
    value: (machine) => Number(/약\s*([\d.]+)\s*매/.exec(machine.slot?.netIncrease || "")?.[1]) || null,
    ranges: [
      { id: "all", label: "전체" },
      { id: "low", label: "저순증", hint: "3매 미만", min: 0, max: 3 },
      { id: "mid", label: "중순증", hint: "3~5매", min: 3, max: 5 },
      { id: "high", label: "고순증", hint: "5매 이상", min: 5, max: Infinity }
    ]
  },
  {
    key: "coin",
    title: "코인 단가",
    value: (machine) => machine.slot?.coinPriceYen ?? null,
    ranges: [
      { id: "all", label: "전체" },
      { id: "mild", label: "마일드", hint: "3.2엔 이하", min: 0, max: 3.3 },
      { id: "standard", label: "표준", hint: "3.3~3.6엔", min: 3.3, max: 3.7 },
      { id: "rough", label: "거침", hint: "3.7엔 이상", min: 3.7, max: Infinity }
    ]
  }
];

const state = {
  machines: [],
  query: "",
  category: "all",
  year: "all",
  status: "all",
  odds: "all",
  net: "all",
  coin: "all",
  expanded: new Set(),
  aiBusy: false,
  lastAIRequestAt: 0
};

const elements = {
  list: document.querySelector("#machine-list"),
  count: document.querySelector("#result-count"),
  search: document.querySelector("#machine-search"),
  searchForm: document.querySelector("#search-form"),
  clearSearch: document.querySelector("#clear-search"),
  empty: document.querySelector("#empty-state"),
  categoryFilters: document.querySelector("#category-filters"),
  yearFilters: document.querySelector("#year-filters"),
  oddsFilters: document.querySelector("#odds-filters"),
  slotFilters: document.querySelector("#slot-filters"),
  statusFilter: document.querySelector("#status-filter"),
  machineDialog: document.querySelector("#machine-dialog"),
  dialogContent: document.querySelector("#dialog-content"),
  recommendDialog: document.querySelector("#recommend-dialog"),
  recommendBody: document.querySelector("#recommend-body"),
  aiDialog: document.querySelector("#ai-dialog"),
  aiMachineSelect: document.querySelector("#ai-machine-select"),
  aiMessages: document.querySelector("#ai-messages"),
  aiForm: document.querySelector("#ai-question-form"),
  aiQuestion: document.querySelector("#ai-question"),
  aiSubmit: document.querySelector("#ai-submit"),
  aiCharacterCount: document.querySelector("#ai-character-count"),
  aiError: document.querySelector("#ai-error"),
  aiModeBadge: document.querySelector("#ai-mode-badge")
};

const probabilityLabels = {
  base: "기본 확률",
  symbolHit: "당첨",
  charge: "챠지",
  highState: "고확률",
  rushHit: "RUSH 중",
  cz: "CZ 합산",
  at: "AT 초당첨",
  episodeBonus: "에피소드 보너스"
};

const confidenceLabels = {
  official: "공식",
  "multi-source": "복수 자료",
  secondary: "전문 매체",
  "needs-review": "재확인 필요"
};

function escapeHtml(value = "") {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#039;");
}

function formatDate(dateString) {
  return new Intl.DateTimeFormat("ko-KR", {
    year: "numeric",
    month: "2-digit",
    day: "2-digit"
  }).format(new Date(`${dateString}T00:00:00`));
}

function normalize(value) {
  return String(value ?? "").normalize("NFKC").toLocaleLowerCase("ko-KR");
}

function machineSearchText(machine) {
  return normalize([
    machine.nameKo,
    machine.officialNameJa,
    machine.maker,
    machine.brand,
    ...(machine.aliases || [])
  ].join(" "));
}

function hitDenominator(machine) {
  const { base, symbolHit } = machine.probabilities;
  return Number(String(symbolHit ?? base ?? "").split("1/")[1]?.replaceAll(",", "")) || null;
}

function matchesSlotFilters(machine) {
  return SLOT_FILTERS.every(({ key, value, ranges }) => {
    if (state[key] === "all") return true;
    const { min, max } = ranges.find((range) => range.id === state[key]);
    const number = value(machine);
    return number !== null && number >= min && number < max;
  });
}

function matchesOdds(machine) {
  if (state.odds === "all") return true;
  const { min, max } = ODDS_RANGES.find((range) => range.id === state.odds);
  const denominator = hitDenominator(machine);
  return denominator !== null && denominator >= min && denominator < max;
}

function currentResults() {
  const query = normalize(state.query.trim());
  return state.machines.filter((machine) => {
    const matchesQuery = !query || machineSearchText(machine).includes(query);
    const matchesCategory = state.category === "all" || machine.machineType === state.category;
    const matchesYear = state.year === "all" || machine.releaseDate.startsWith(state.year);
    const matchesStatus = state.status === "all" || machine.verification.status === state.status;
    return matchesQuery && matchesCategory && matchesYear && matchesStatus && matchesOdds(machine) && matchesSlotFilters(machine);
  });
}

function accentFor(machine) {
  const total = [...machine.id].reduce((sum, char) => sum + char.charCodeAt(0), 0);
  return accents[total % accents.length];
}

function valueOrDash(value, suffix = "") {
  return value === null || value === undefined ? "—" : `${value}${suffix}`;
}

function renderYearFilters() {
  const years = [...new Set(state.machines.map((machine) => machine.releaseDate.slice(0, 4)))]
    .sort((a, b) => b.localeCompare(a));
  elements.yearFilters.innerHTML = ["all", ...years].map((year) => `
    <button class="filter-pill ${year === state.year ? "is-active" : ""}"
      type="button" data-year="${escapeHtml(year)}" aria-pressed="${year === state.year}">
      ${year === "all" ? "전체" : escapeHtml(year)}
    </button>
  `).join("");
}

function renderSlotFilters() {
  elements.slotFilters.hidden = state.category !== "slot";
  elements.slotFilters.innerHTML = SLOT_FILTERS.map(({ key, title, ranges }) => `
    <div class="filter-group" role="group" aria-label="${title}">
      <span class="filter-caption">${title}</span>
      ${ranges.map(({ id, label, hint }) => `
        <button class="filter-pill ${id === state[key] ? "is-active" : ""}"
          type="button" data-slot-filter="${key}" data-value="${id}" aria-pressed="${id === state[key]}">
          ${label}${hint ? ` <small>${hint}</small>` : ""}
        </button>
      `).join("")}
    </div>
  `).join("");
}

function renderOddsFilters() {
  elements.oddsFilters.hidden = state.category !== "pachinko";
  elements.oddsFilters.innerHTML = ODDS_RANGES.map(({ id, label }) => `
    <button class="filter-pill ${id === state.odds ? "is-active" : ""}"
      type="button" data-odds="${id}" aria-pressed="${id === state.odds}">
      ${label}
    </button>
  `).join("");
}

function formatApprox(value) {
  return typeof value === "string" ? value.replace(/^約\s*/, "약 ") : value;
}

function hasSplitHit(machine) {
  const { base, symbolHit, charge } = machine.probabilities;
  return Boolean(charge) || Boolean(symbolHit && symbolHit !== base);
}

function rushEntryRate(machine) {
  return machine.rush.totalEntryRatePercent ?? machine.rush.entryRatePercent;
}

function baseGamesNumber(machine) {
  const match = /([\d.]+)\s*G/.exec(machine.slot?.baseGames || "");
  return match ? Number(match[1]) : null;
}

// 설정별 CZ(또는 보너스) 확률이 없는 기종은 AT 확률로 계산하고 라벨도 바꾼다.
function costBasis(machine) {
  const hasPrimary = machine.settings?.some((setting) => /1\/[\d.]+/.test(setting.czProbability || ""));
  return hasPrimary
    ? { key: "czProbability", label: machine.slot?.settingsPrimaryLabel || "CZ" }
    : { key: "atProbability", label: "AT" };
}

// 설정1 값이 없는 기종(설정1 비탑재 등)은 값이 있는 가장 낮은 설정을 기준으로 한다.
function lowestCostSetting(machine) {
  const { key } = costBasis(machine);
  return machine.settings?.find((setting) => /1\/[\d.]+/.test(setting[key] || "")) ?? machine.settings?.[0];
}

function investCostYen(machine, setting, confidence = 0.8) {
  const games = baseGamesNumber(machine);
  const odds = /1\/([\d.]+)/.exec(setting?.[costBasis(machine).key] || "");
  if (!games || !odds) return null;
  const spins = Math.log(1 - confidence) / Math.log(1 - 1 / Number(odds[1]));
  return Math.round((spins * 50 / games) * 20 / 100) * 100;
}

// 화면에 기준으로 보여줄 설정: AT 확률이 공개된 가장 낮은 설정(보통 설정1).
function lowestSetting(machine) {
  return machine.settings?.find((setting) => /1\/[\d.]+/.test(setting.atProbability || "")) ?? machine.settings?.[0];
}

function slotCardCzSpecs(machine) {
  return [
    [`CZ 확률(설정${lowestSetting(machine)?.setting ?? 1})`, valueOrDash(machine.slot?.czEntry)],
    ["CZ 돌파율", valueOrDash(machine.slot?.czBreakRate)]
  ];
}

function payoutLabel(label) {
  return String(label)
    .replace(/個/g, "개").replace(/回/g, "회").replace(/[＋]/g, "+")
    .replace(/（/g, "(").replace(/）/g, ")")
    .replace(/確変/g, "확변").replace(/通常/g, "통상").replace(/時短/g, "시단")
    .replace(/出玉なし/g, "지급 없음").replace(/リセット/g, "리셋");
}

function payoutStages(machine) {
  const charts = Array.isArray(machine.visualGuide?.distributionCharts) ? machine.visualGuide.distributionCharts : [
    { title: "초기 당첨 배분", source: "initial" },
    { title: "RUSH 중 배분", source: "rush" }
  ];
  return charts
    .map((chart) => ({
      title: chart.title,
      items: (machine.payouts?.[chart.source] || []).filter((item) => typeof item.ratePercent === "number" && item.ratePercent > 0)
    }))
    .filter((stage) => stage.items.length);
}

function payoutBar(stage) {
  const { title, items } = stage;
  const total = items.reduce((sum, item) => sum + item.ratePercent, 0);
  const alphaOf = (index) => (items.length === 1 ? 1 : 1 - (index / items.length) * 0.65).toFixed(2);
  const segments = items.map((item, index) =>
    `<i style="flex:${item.ratePercent / total};--seg:${alphaOf(index)}"></i>`).join("");
  const legend = items.map((item, index) =>
    `<li><i style="--seg:${alphaOf(index)}"></i><span>${escapeHtml(payoutLabel(item.label))}</span><b>${item.ratePercent}%</b></li>`).join("");
  return `<div class="payout-bar"><small>${escapeHtml(title)}</small><div class="payout-bar-track" aria-hidden="true">${segments}</div><ul class="payout-legend">${legend}</ul></div>`;
}

function payoutStagesHtml(machine) {
  const stages = payoutStages(machine);
  if (!stages.length) return "";
  return `<p class="payout-note">당첨 배분 · 1회 당첨 시 지급 구슬 수와 비율</p>${stages.map(payoutBar).join("")}`;
}

function slotCardSecondSpecs(machine) {
  const low = lowestCostSetting(machine);
  const settingNote = low && low.setting !== 1 ? `설정${low.setting}·` : "";
  return [
    [`${costBasis(machine).label}까지 투자(${settingNote}80%·천장 미반영)`, valueOrDash(costText(investCostYen(machine, low)))],
    ["AT 천장", valueOrDash(machine.slot?.atCeiling)]
  ];
}

function rushCardSpecs(machine) {
  const { rushHit, highState } = machine.probabilities;
  const { spins, remainingHolds, timeShortSpins } = machine.rush;
  let spinText = "—";
  if (spins != null) spinText = remainingHolds != null ? `${spins}회 + ${remainingHolds}회` : `${spins}회`;
  else if (timeShortSpins != null) spinText = `${timeShortSpins}회(시단)`;
  return [
    ["RUSH 중 확률", formatApprox(valueOrDash(rushHit ?? highState))],
    ["RUSH 회전수", spinText]
  ];
}

function pachinkoCardSpecs(machine) {
  const { base, symbolHit, charge } = machine.probabilities;
  const split = hasSplitHit(machine);
  const showHit = split && Boolean(symbolHit);
  const main = [
    showHit ? ["당첨", formatApprox(valueOrDash(symbolHit))] : [split ? "합산 확률" : "기본 확률", formatApprox(valueOrDash(base))],
    ["RUSH 돌입률", valueOrDash(rushEntryRate(machine), "%")],
    ["계속률", valueOrDash(machine.rush.continuationRatePercent, "%")]
  ];
  const extra = [];
  if (showHit) extra.push(["합산 확률", formatApprox(valueOrDash(base))]);
  if (charge) extra.push(["챠지", formatApprox(valueOrDash(charge))]);
  if (machine.border) extra.push(["보더(4엔·1,000엔당)", `${machine.border.spinsPer1000Yen}회전`]);
  return { main, extra };
}

function specGrid(specs, extraClass = "") {
  if (!specs.length) return "";
  return `<div class="card-specs ${extraClass}" data-count="${specs.length}">
    ${specs.map(([label, value]) => `<div><small>${escapeHtml(label)}</small><b>${escapeHtml(value)}</b></div>`).join("")}
  </div>`;
}

function machineCard(machine) {
  const accent = accentFor(machine);
  const fullImageUrl = machine.visualGuide?.mainImage?.url;
  const thumbUrl = fullImageUrl && `./assets/images/thumbs/${machine.id}.webp`;
  const isSlot = machine.machineType === "slot";
  const id = escapeHtml(machine.id);
  const open = state.expanded.has(machine.id);
  let mainSpecs;
  let moreHtml;
  if (isSlot) {
    mainSpecs = [
      [`설정${lowestSetting(machine)?.setting ?? 1} AT`, valueOrDash(lowestSetting(machine)?.atProbability)],
      ["설정6 기계할", valueOrDash(machine.settings?.[machine.settings.length - 1]?.payoutRate)],
      ["1,000엔당 게임", baseGamesNumber(machine) ? `약 ${baseGamesNumber(machine)}G` : "—"]
    ];
    moreHtml = specGrid(slotCardSecondSpecs(machine), "card-specs-rush") + specGrid(slotCardCzSpecs(machine), "card-specs-rush")
      + specGrid([["아침 리셋 천장", valueOrDash(machine.slot?.resetCeiling)]], "card-specs-rush");
  } else {
    const { main, extra } = pachinkoCardSpecs(machine);
    mainSpecs = main;
    moreHtml = specGrid(extra, "card-specs-rush") + specGrid(rushCardSpecs(machine), "card-specs-rush") + payoutStagesHtml(machine);
  }
  return `
    <article class="machine-card" data-machine-id="${id}" style="--card-accent:${accent}">
      ${thumbUrl ? `<button class="card-thumb" type="button" data-open-machine="${id}" aria-label="${escapeHtml(machine.nameKo)} 상세 보기"><img src="${escapeHtml(thumbUrl)}" alt="" loading="lazy" decoding="async"
        onerror="this.onerror=null;this.src='${escapeHtml(fullImageUrl)}'"></button>` : ""}
      <div class="card-body">
      <div class="card-top">
        <span class="format-badge">${escapeHtml(machine.format)} · ${isSlot ? "슬롯" : "파칭코"}</span>
        <span class="date">${escapeHtml(formatDate(machine.releaseDate))}</span>
      </div>
      <p class="maker">${escapeHtml(machine.brand || machine.maker)}</p>
      <h3>${escapeHtml(machine.nameKo)}</h3>
      <p class="official-name" lang="ja">${escapeHtml(machine.officialNameJa)}</p>
      ${specGrid(mainSpecs)}
      <button class="card-more" type="button" data-toggle-more aria-expanded="${open}" aria-controls="more-${id}">
        <span>${open ? "접기" : "더보기"}</span>
        <svg viewBox="0 0 12 8" aria-hidden="true"><path d="M1 1.5l5 5 5-5"/></svg>
      </button>
      <div class="card-more-panel" id="more-${id}" data-open="${open}">
        <div class="card-more-inner">
          ${moreHtml}
          <button class="card-detail-button" type="button" data-open-machine="${id}">상세페이지 <span aria-hidden="true">→</span></button>
        </div>
      </div>
      <span class="review-chip">${machine.verification.status === "verified" ? "검증 완료" : "일부 수치 재확인 필요"}</span>
      </div>
    </article>
  `;
}

function renderMachines() {
  const results = currentResults();
  elements.count.textContent = results.length;
  elements.list.setAttribute("aria-busy", "false");
  elements.list.innerHTML = results.map(machineCard).join("");
  elements.list.hidden = results.length === 0;
  elements.empty.hidden = results.length !== 0;
  elements.clearSearch.hidden = !state.query && state.category === "all" && state.year === "all" && state.status === "all";
}

function resetFilters() {
  state.query = "";
  state.category = "all";
  state.year = "all";
  state.status = "all";
  state.odds = "all";
  state.net = "all";
  state.coin = "all";
  elements.search.value = "";
  elements.statusFilter.value = "all";
  renderCategoryFilters();
  renderYearFilters();
  renderOddsFilters();
  renderSlotFilters();
  renderMachines();
}

function renderCategoryFilters() {
  const labels = { all: "전체", pachinko: "파칭코", slot: "슬롯" };
  elements.categoryFilters.innerHTML = Object.entries(labels).map(([category, label]) => `
    <button class="filter-pill ${category === state.category ? "is-active" : ""}"
      type="button" data-category="${category}" aria-pressed="${category === state.category}">
      ${label}
    </button>
  `).join("");
}

function costText(yen) {
  return yen ? `약 ${yen.toLocaleString("ko-KR")}엔` : null;
}

function detailSpecs(machine) {
  if (machine.machineType === "slot") {
    const items = [
      ["구분", machine.slot?.type],
      ["순증", machine.slot?.netIncrease],
      ["베이스", machine.slot?.baseGames],
      ["코인 단가", machine.slot?.coinPriceYen ? `약 ${machine.slot.coinPriceYen.toFixed(1)}엔` : null],
      [`${costBasis(machine).label}까지 투자 (설정${lowestCostSetting(machine)?.setting ?? 1}·80%·천장 미반영)`, costText(investCostYen(machine, lowestCostSetting(machine)))],
      [`${costBasis(machine).label}까지 투자 (설정6·80%·천장 미반영)`, costText(investCostYen(machine, machine.settings?.[machine.settings.length - 1]))],
      [`CZ 확률 (설정${lowestSetting(machine)?.setting ?? 1})`, machine.slot?.czEntry],
      ["CZ 돌파율", machine.slot?.czBreakRate],
      ["AT 초기", machine.slot?.initialATCoins],
      [machine.slot?.primaryCeilingLabel || "CZ 천장", machine.slot?.czCeiling],
      ["AT 천장", machine.slot?.atCeiling],
      ["아침 리셋 천장 (설정 변경 시)", machine.slot?.resetCeiling]
    ];
    return items.map(([label, value]) => `<div><small>${label}</small><b>${escapeHtml(valueOrDash(value))}</b></div>`).join("");
  }
  const probabilities = machine.probabilities;
  const split = hasSplitHit(machine);
  const probabilityOrder = split
    ? ["symbolHit", "charge", "base", "highState", "rushHit"]
    : ["base", "symbolHit", "charge", "highState", "rushHit"];
  const probabilityItems = probabilityOrder
    .filter((key) => probabilities[key] && !(key === "symbolHit" && !split))
    .map((key) => {
      const label = key === "base" && split ? "합산 확률" : (probabilityLabels[key] || key);
      return `<div><small>${escapeHtml(label)}</small><b>${escapeHtml(formatApprox(probabilities[key]))}</b></div>`;
    });

  const rushItems = [
    ["RUSH 진입", valueOrDash(rushEntryRate(machine), "%")],
    ["계속률", valueOrDash(machine.rush.continuationRatePercent, "%")],
    ["회전수", valueOrDash(machine.rush.spins, "회")],
    ["잔여 보류", valueOrDash(machine.rush.remainingHolds, "개")]
  ].map(([label, value]) => `<div><small>${label}</small><b>${escapeHtml(value)}</b></div>`);

  const borderItem = machine.border
    ? [`<div><small>보더 (4엔·1,000엔당)</small><b>${escapeHtml(machine.border.spinsPer1000Yen)}회전</b></div>`]
    : [];

  return [...probabilityItems, ...borderItem, ...rushItems].join("");
}

const HAMARI_SPINS = [100, 250, 500, 750, 1000, 1500];

function hamariSection(machine) {
  if (machine.machineType === "slot") return "";
  const odds = /1\/([\d.]+)/.exec(machine.probabilities?.base || "");
  if (!odds) return "";
  const n = Number(odds[1]);
  const rows = HAMARI_SPINS.map((spins) => {
    const miss = Math.pow(1 - 1 / n, spins) * 100;
    return `<tr><td><b>${spins.toLocaleString("ko-KR")}회전</b></td><td>${(100 - miss).toFixed(1)}%</td><td>${miss.toFixed(1)}%</td></tr>`;
  }).join("");
  const border = machine.border
    ? `<p class="payout-note">보더 ${escapeHtml(machine.border.spinsPer1000Yen)}회전(1,000엔·${escapeHtml(machine.border.exchange)}) · ${escapeHtml(machine.border.source)} 산출${machine.border.condition ? ` · ${escapeHtml(machine.border.condition)}` : ""}. 손익분기 기준일 뿐 홀의 실제 회전율은 아닙니다.</p>`
    : "";
  return foldSection("하마리 확률 (회전수별)", `
    <div class="payout-wrap">
      <table class="payout-table">
        <thead><tr><th>회전수</th><th>당첨 확률</th><th>하마리 확률</th></tr></thead>
        <tbody>${rows}</tbody>
      </table>
    </div>
    <p class="payout-note">${escapeHtml(formatApprox(machine.probabilities.base))} 기준 · 매 회전 독립 확률 근사 · 하마리 = 그 회전수 동안 당첨이 없을 확률</p>
    ${border}`);
}

function slotSettingsTable(machine) {
  if (machine.machineType !== "slot" || !Array.isArray(machine.settings)) return "";
  return `
    <div class="detail-section">
      <div class="slot-setting-heading">
        <h3>설정별 확률 · 기계할</h3>
        <span>공개 스펙 기준</span>
      </div>
      <div class="payout-wrap">
        <table class="payout-table slot-settings-table">
          <thead><tr><th>설정</th><th>${escapeHtml(machine.slot?.settingsPrimaryLabel || "CZ 합산")}</th><th>AT 초당첨</th><th>기계할</th></tr></thead>
          <tbody>${machine.settings.map((row) => `
            <tr><td><b>${escapeHtml(row.setting)}</b></td><td>${escapeHtml(row.czProbability)}</td><td>${escapeHtml(row.atProbability)}</td><td>${escapeHtml(row.payoutRate)}</td></tr>
          `).join("")}</tbody>
        </table>
      </div>
    </div>
  `;
}

function foldSection(title, bodyHtml, { kind = "", className = "" } = {}) {
  if (!bodyHtml) return "";
  return `
    <details class="analysis-item detail-fold ${className}">
      <summary>
        <span class="analysis-title">${escapeHtml(title)}</span>
        ${kind ? `<small>${escapeHtml(kind)}</small>` : ""}
      </summary>
      <div class="detail-fold-body">${bodyHtml}</div>
    </details>
  `;
}

const analysisKindLabels = { mode: "모드·구간", condition: "스루·천국", return: "引き戻し" };

function analysisCell(value) {
  return value === null || value === undefined || value === "" ? "—" : escapeHtml(String(value));
}

function analysisTable(table) {
  if (!Array.isArray(table.columns) || !Array.isArray(table.rows) || !table.rows.length) return "";
  return `
    <div class="analysis-table-block">
      ${table.caption ? `<h4>${escapeHtml(table.caption)}</h4>` : ""}
      <div class="payout-wrap">
        <table class="payout-table analysis-table">
          <thead><tr>${table.columns.map((column) => `<th>${escapeHtml(column)}</th>`).join("")}</tr></thead>
          <tbody>${table.rows.map((row) => `<tr>${row.map((cell, index) => (index === 0 ? `<td><b>${analysisCell(cell)}</b></td>` : `<td>${analysisCell(cell)}</td>`)).join("")}</tr>`).join("")}</tbody>
        </table>
      </div>
      ${table.note ? `<p class="analysis-note">${escapeHtml(table.note)}</p>` : ""}
    </div>
  `;
}

function analysisItems(items) {
  if (!Array.isArray(items) || !items.length) return "";
  return `
    <dl class="analysis-items">
      ${items.map((item) => `
        <div>
          <dt>${escapeHtml(item.label)}</dt>
          <dd>${analysisCell(item.value)}${item.note ? `<small>${escapeHtml(item.note)}</small>` : ""}</dd>
        </div>
      `).join("")}
    </dl>
  `;
}

function analysisSections(machine) {
  const analysis = machine.analysis;
  if (!analysis || !Array.isArray(analysis.sections) || !analysis.sections.length) return "";
  return `
    <div class="detail-section analysis-block">
      <div class="analysis-heading">
        <h3>해석 정보</h3>
        <span class="analysis-badge">비공식</span>
      </div>
      ${analysis.notice ? `<p class="analysis-notice">${escapeHtml(analysis.notice)}</p>` : ""}
      ${analysis.sections.map((section) => `
        <details class="analysis-item">
          <summary>
            <span class="analysis-title">${escapeHtml(section.title)}</span>
            ${analysisKindLabels[section.kind] ? `<small>${analysisKindLabels[section.kind]}</small>` : ""}
          </summary>
          <div class="analysis-body">
            ${section.intro ? `<p class="analysis-intro">${escapeHtml(section.intro)}</p>` : ""}
            ${(section.tables || []).map(analysisTable).join("")}
            ${analysisItems(section.items)}
            ${Array.isArray(section.notes) && section.notes.length ? `<ul class="analysis-notes">${section.notes.map((note) => `<li>${escapeHtml(note)}</li>`).join("")}</ul>` : ""}
            ${Array.isArray(section.sources) && section.sources.length ? `
              <p class="analysis-sources">출처: ${section.sources.map((source) => `<a href="${escapeHtml(source.url)}" target="_blank" rel="noreferrer noopener">${escapeHtml(source.title)} ↗</a>`).join(" · ")}</p>
            ` : ""}
          </div>
        </details>
      `).join("")}
    </div>
  `;
}

function customizationSection(machine) {
  const custom = machine.customization;
  if (!custom?.groups?.length) return "";
  const body = `
    ${custom.how ? `<p class="analysis-intro">${escapeHtml(custom.how)}</p>` : ""}
    ${custom.images?.length ? `
      <div class="custom-photos">
        ${custom.images.map((image) => `
          <figure>
            <a href="${escapeHtml(image.url)}" target="_blank" rel="noreferrer noopener">
              <img src="${escapeHtml(image.url)}" alt="${escapeHtml(`${machine.nameKo} ${image.caption}`)}" width="${Number(image.width)}" height="${Number(image.height)}" loading="lazy" decoding="async">
            </a>
            <figcaption>${escapeHtml(image.caption)}</figcaption>
          </figure>
        `).join("")}
      </div>
      <p class="analysis-sources">사진 출처: <a href="${escapeHtml(custom.imageCredit.url)}" target="_blank" rel="noreferrer noopener">${escapeHtml(custom.imageCredit.title)} ↗</a></p>
    ` : ""}
    ${custom.groups.map((group) => `
      <div class="analysis-table-block">
        <h4>${escapeHtml(group.state)}</h4>
        <table class="custom-table">
          <thead><tr><th>커스텀</th><th>효과·선택지</th></tr></thead>
          <tbody>${group.items.map((item) => `
            <tr>
              <td><b>${escapeHtml(item.name)}</b>${item.nameJa ? `<small lang="ja">${escapeHtml(item.nameJa)}</small>` : ""}</td>
              <td>${analysisCell(item.effect)}</td>
            </tr>
          `).join("")}</tbody>
        </table>
      </div>
    `).join("")}
    ${custom.stats?.length ? `
      <div class="custom-stats">
        <h4>커스텀 연출이 나왔을 때의 수치</h4>
        <p class="analysis-note">신뢰도: 그 연출이 나왔을 때 당첨될 확률 · 당첨 점유율: 전체 당첨 중 그 연출이 함께 나오는 비율 · 출현율: 연출이 나오는 빈도</p>
        ${custom.stats.map(analysisTable).join("")}
        <p class="analysis-sources">수치 출처: <a href="${escapeHtml(custom.statsSource.url)}" target="_blank" rel="noreferrer noopener">${escapeHtml(custom.statsSource.title)} ↗</a> (비공식 매체 수치)</p>
      </div>
    ` : ""}
    ${custom.note ? `<p class="analysis-note">${escapeHtml(custom.note)}</p>` : ""}
    <p class="analysis-sources">출처: ${custom.sources.map((source) => `<a href="${escapeHtml(source.url)}" target="_blank" rel="noreferrer noopener">${escapeHtml(source.title)} ↗</a>`).join(" · ")} · ${escapeHtml(custom.checkedAt)} 확인</p>
  `;
  return foldSection("연출 커스텀", body, { className: "fold-custom" });
}

function endScreenSection(machine) {
  const screens = machine.endScreens;
  if (!screens?.groups?.length) return "";
  const body = `
    ${screens.groups.map((group) => `
      <div class="end-group">
        <h4>${escapeHtml(group.title)}</h4>
        ${(group.tables || []).map(analysisTable).join("")}
        ${group.images?.length ? `
          <div class="end-photos">
            ${group.images.map((image) => `
              <figure>
                <a href="${escapeHtml(image.url)}" target="_blank" rel="noreferrer noopener">
                  <img src="${escapeHtml(image.url)}" alt="${escapeHtml(`${machine.nameKo} ${image.caption}`)}" width="${Number(image.width)}" height="${Number(image.height)}" loading="lazy" decoding="async">
                </a>
                <figcaption>${escapeHtml(image.caption)}</figcaption>
              </figure>
            `).join("")}
          </div>
        ` : ""}
      </div>
    `).join("")}
    ${screens.note ? `<p class="analysis-note">${escapeHtml(screens.note)}</p>` : ""}
    <p class="analysis-sources">표·사진 출처: <a href="${escapeHtml(screens.source.url)}" target="_blank" rel="noreferrer noopener">${escapeHtml(screens.source.title)} ↗</a> (비공식 매체 정보) · ${escapeHtml(screens.checkedAt)} 확인</p>
  `;
  return foldSection("CZ·AT 종료 화면 시사", body, { className: "fold-end" });
}

function payoutRows(items) {
  return items.map((item) => `
    <tr>
      <td>${escapeHtml(item.label)}</td>
      <td>${item.payoutBalls === null ? "—" : `${item.payoutBalls.toLocaleString("ko-KR")}개`}</td>
      <td>${item.ratePercent === null ? "—" : `${item.ratePercent}%`}</td>
      <td>${escapeHtml(item.destination || "종료/통상")}</td>
      <td class="${item.confidence === "needs-review" ? "confidence" : ""}">${escapeHtml(confidenceLabels[item.confidence] || item.confidence)}</td>
    </tr>
  `).join("");
}

function payoutTable(title, items) {
  if (!items.length) return "";
  return foldSection(title, `
    <div class="payout-wrap">
      <table class="payout-table">
        <thead><tr><th>구분</th><th>출옥</th><th>비율</th><th>이동</th><th>근거</th></tr></thead>
        <tbody>${payoutRows(items)}</tbody>
      </table>
    </div>
  `);
}

const chartColors = ["#ff4d00", "#ff8a50", "#ffb899", "#a3a3a3", "#525252"];

function donutGradient(items) {
  let cursor = 0;
  const segments = items.map((item, index) => {
    const rate = Number(item.ratePercent) || 0;
    const start = cursor;
    cursor += rate;
    return `${chartColors[index % chartColors.length]} ${start}% ${cursor}%`;
  });
  if (cursor < 100) segments.push(`var(--track) ${cursor}% 100%`);
  return `conic-gradient(${segments.join(", ")})`;
}

function donutChart(title, items, centerValue, centerLabel) {
  return `
    <article class="donut-card">
      <h4>${escapeHtml(title)}</h4>
      <div class="donut-layout">
        <div class="donut" style="--donut:${donutGradient(items)}" role="img"
          aria-label="${escapeHtml(items.map((item) => `${item.label} ${item.ratePercent}%`).join(", "))}">
          <div><strong>${escapeHtml(centerValue)}</strong><span>${escapeHtml(centerLabel)}</span></div>
        </div>
        <ul class="donut-legend">
          ${items.map((item, index) => `
            <li><i style="--legend:${chartColors[index % chartColors.length]}"></i>
              <span>${escapeHtml(item.label)}</span><b>${escapeHtml(item.ratePercent)}%</b>
            </li>
          `).join("")}
        </ul>
      </div>
    </article>
  `;
}

function flowOutcome(item) {
  const allowedTones = new Set(["return", "rush", "premium", "reset"]);
  const tone = allowedTones.has(item.tone) ? ` is-${item.tone}` : "";
  const description = escapeHtml(item.description || "").replace(/\n/g, "<br>");
  return `
    <article class="flow-outcome${tone}" role="listitem">
      <small>${escapeHtml(item.rate)}</small>
      <h4>${escapeHtml(item.title)}</h4>
      <p>${description}</p>
      <span class="flow-route-label">${escapeHtml(item.route)}</span>
    </article>
  `;
}

function visualGameFlow(machine) {
  const guide = machine.visualGuide;
  if (!guide?.mainImage || !Array.isArray(guide.steps) || !guide.flowDiagram) return "";
  const flow = guide.flowDiagram;
  const sourceUrl = guide.mainImage.sourceUrl;
  const rushImage = guide.rushScreen || guide.steps.find((step) => step.phase.includes("RUSH"))?.image;
  const officialImages = Array.isArray(guide.translatedImages)
    ? guide.translatedImages
    : guide.steps.map((step) => ({ phase: step.phase, title: step.title, ...step.image }));
  const gallery = {
    heading: `${machine.maker} 공식 이미지 · 한국어 번역본`,
    linkLabel: "공식 제품 페이지",
    sourceUrl,
    note: "원본 이미지의 수치와 구성은 유지하고 일본어 핵심 안내를 PhotoCraft로 한국어 덧입힘 처리한 번역본입니다.",
    ...guide.gallery
  };
  const isSlot = machine.machineType === "slot";
  const keyStats = Array.isArray(guide.keyStats) ? guide.keyStats : [
    { value: machine.probabilities.base, label: "통상시 대당첨" },
    { value: `${machine.rush.totalEntryRatePercent ?? machine.rush.entryRatePercent}%`, label: "RUSH 진입" },
    { value: `${machine.rush.continuationRatePercent}%`, label: "RUSH 계속률" }
  ];
  const initialRate = machine.rush.totalEntryRatePercent ?? machine.rush.entryRatePercent;
  const initialCenter = initialRate === null || initialRate === undefined ? "—" : `${initialRate}%`;
  const premiumRush = [...(machine.payouts?.rush || [])].sort((a, b) => (b.payoutBalls || 0) - (a.payoutBalls || 0))[0];
  const distributionCharts = Array.isArray(guide.distributionCharts) ? guide.distributionCharts : [
    { title: "초기 당첨 배분", source: "initial", centerValue: initialCenter, centerLabel: "RUSH 진입" },
    { title: "RUSH 중 배분", source: "rush", centerValue: `${premiumRush?.ratePercent ?? "-"}%`, centerLabel: premiumRush ? `${premiumRush.payoutBalls}개` : "최대 출옥" }
  ];
  return `
    <div class="visual-flow-section">
      <div class="visual-section-heading">
        <p>${isSlot ? "통상시에서 CZ·AT와 상위 구간까지의 이동을 이미지와 수치로 정리했습니다." : "초당첨에서 RUSH까지의 이동과 출옥 배분을 이미지와 비율로 정리했습니다."}</p>
      </div>
      <div class="machine-visual-intro">
        <figure class="machine-product-shot">
          <img src="${escapeHtml(guide.mainImage.url)}" alt="${escapeHtml(guide.mainImage.alt)}"
            loading="lazy" decoding="async">
          <figcaption>${escapeHtml(guide.mainImage.caption)} ·
            <a href="${escapeHtml(sourceUrl)}" target="_blank" rel="noreferrer noopener">${escapeHtml(guide.mainImage.credit)} ↗</a>
          </figcaption>
        </figure>
        <div class="flow-key-numbers">
          <p>핵심 구조</p>
          ${keyStats.map((item) => `<strong>${escapeHtml(item.value)}</strong><span>${escapeHtml(item.label)}</span>`).join("")}
        </div>
      </div>
      <section class="game-flow-map" aria-label="${escapeHtml(flow.ariaLabel || `${machine.nameKo} 게임 진행 흐름`)}">
        <header class="flow-stage flow-normal-stage">
          <small>${escapeHtml(flow.normal.eyebrow)}</small><strong>${escapeHtml(flow.normal.title)}</strong><span>${escapeHtml(flow.normal.detail)}</span>
        </header>
        <div class="flow-connector flow-connector-down" aria-hidden="true"><span>${escapeHtml(flow.initialConnector)}</span></div>
        <div class="flow-branch-group" style="--branch-count:${flow.initialOutcomes.length}" role="list" aria-label="${escapeHtml(flow.initialAriaLabel)}">
          ${flow.initialOutcomes.map(flowOutcome).join("")}
        </div>
        <div class="flow-merge" aria-hidden="true"><span>${escapeHtml(flow.mergeLabel)}</span></div>
        <article class="flow-stage flow-rush-stage">
          ${rushImage ? `<a class="flow-rush-image" href="${escapeHtml(rushImage.sourceUrl || sourceUrl)}" target="_blank" rel="noreferrer noopener"><img src="${escapeHtml(rushImage.url)}" alt="${escapeHtml(rushImage.alt)}" loading="lazy" decoding="async"><span>이미지 출처 ↗</span></a>` : ""}
          <div><small>${escapeHtml(flow.rush.eyebrow)}</small><h4>${escapeHtml(flow.rush.title)}</h4><p>${escapeHtml(flow.rush.detail)}</p></div>
        </article>
        <div class="flow-connector flow-connector-down" aria-hidden="true"><span>${escapeHtml(flow.rushConnector)}</span></div>
        <div class="flow-branch-group" style="--branch-count:${flow.rushOutcomes.length}" role="list" aria-label="${escapeHtml(flow.rushAriaLabel)}">
          ${flow.rushOutcomes.map(flowOutcome).join("")}
        </div>
        ${flow.secondaryRush ? `
          <div class="flow-connector flow-connector-down" aria-hidden="true"><span>${escapeHtml(flow.secondaryConnector)}</span></div>
          <article class="flow-stage flow-rush-stage is-text-only">
            <div><small>${escapeHtml(flow.secondaryRush.eyebrow)}</small><h4>${escapeHtml(flow.secondaryRush.title)}</h4><p>${escapeHtml(flow.secondaryRush.detail)}</p></div>
          </article>
          <div class="flow-connector flow-connector-down" aria-hidden="true"><span>${escapeHtml(flow.secondaryRushConnector)}</span></div>
          <div class="flow-branch-group" style="--branch-count:${flow.secondaryOutcomes.length}" role="list" aria-label="${escapeHtml(flow.secondaryAriaLabel)}">
            ${flow.secondaryOutcomes.map(flowOutcome).join("")}
          </div>
        ` : ""}
        <p class="flow-loop-note"><span aria-hidden="true">↖</span> ${escapeHtml(flow.loopNote)}</p>
      </section>
      ${officialImages.some((item) => item.url) ? `
      <section class="official-flow-gallery" aria-label="${escapeHtml(gallery.heading)}">
        <div class="official-gallery-heading">
          <div><h4>${escapeHtml(gallery.heading)}</h4></div>
          <a href="${escapeHtml(gallery.sourceUrl)}" target="_blank" rel="noreferrer noopener">${escapeHtml(gallery.linkLabel)} ↗</a>
        </div>
        <div class="official-gallery-grid">
          ${officialImages.map((item) => `
            <figure>
              <a href="${escapeHtml(item.sourceUrl || gallery.sourceUrl)}" target="_blank" rel="noreferrer noopener">
                <img src="${escapeHtml(item.url)}" alt="${escapeHtml(item.alt)}" loading="lazy" decoding="async">
              </a>
              <figcaption><small>${escapeHtml(item.phase)}</small><strong>${escapeHtml(item.title)}</strong></figcaption>
            </figure>
          `).join("")}
        </div>
        <p class="official-translation-note">${escapeHtml(gallery.note)}</p>
      </section>` : `
      <section class="official-flow-gallery" aria-label="게임 진행 단계">
        <div class="official-gallery-heading">
          <div><h4>게임 진행 단계</h4></div>
        </div>
        <div class="official-gallery-grid is-text-only">
          ${guide.steps.map((step) => `
            <figure>
              <figcaption><small>${escapeHtml(step.phase)}</small><strong>${escapeHtml(step.title)}</strong><p>${escapeHtml(step.description || "")}</p></figcaption>
            </figure>
          `).join("")}
        </div>
      </section>`}
      <div class="distribution-charts">
        ${distributionCharts.map((chart) => donutChart(
          chart.title,
          machine.payouts[chart.source] || [],
          chart.centerValue,
          chart.centerLabel
        )).join("")}
      </div>
      <p class="visual-source-note">이미지: ${escapeHtml(guide.mainImage.credit)} · 수치: 공개 스펙 자료 대조${isSlot ? " · 기계할은 이론상 장기 평균" : " · 출옥은 지급 기준"}</p>
    </div>
  `;
}

function renderDetail(machine) {
  const accent = accentFor(machine);
  const heroImageUrl = machine.visualGuide?.mainImage?.url && `./assets/images/thumbs/${machine.id}.webp`;
  const isSlot = machine.machineType === "slot";
  const reviewFields = machine.verification.needsReviewFields || [];
  elements.dialogContent.innerHTML = `
    <section class="detail-hero ${heroImageUrl ? "has-image" : ""}" style="--detail-accent:${accent}">
      <div class="detail-hero-text">
      <p class="detail-kicker">${escapeHtml(machine.maker)} · ${escapeHtml(formatDate(machine.releaseDate))}</p>
      <h2 id="dialog-title">${escapeHtml(machine.nameKo)}</h2>
      <p class="detail-official" lang="ja">${escapeHtml(machine.officialNameJa)}</p>
      <div class="detail-badges">
        <span>${escapeHtml(machine.format)} · ${isSlot ? "스마트 슬롯" : "파칭코"}</span>
        <span>${escapeHtml(machine.rush.nameJa || machine.rush.type)}</span>
        <span>${isSlot ? "AT 타입" : "출옥 기준"}</span>
        ${machine.modelCode ? `<span>${escapeHtml(machine.modelCode)}</span>` : ""}
      </div>
      </div>
      ${heroImageUrl ? `<img class="detail-hero-image" src="${escapeHtml(heroImageUrl)}" alt="${escapeHtml(machine.nameKo)}" decoding="async"
        onerror="this.onerror=null;this.src='${escapeHtml(machine.visualGuide.mainImage.url)}'">` : ""}
    </section>
    <div class="detail-body">
      <div class="detail-section">
        <h3>핵심 스펙</h3>
        <div class="spec-table">${detailSpecs(machine)}</div>
      </div>
      ${slotSettingsTable(machine)}
      ${foldSection("게임 플로우 한눈에 보기", visualGameFlow(machine), { className: "fold-visual" })}
      ${foldSection("플레이 흐름", `<ol class="flow-list">${machine.gameFlow.map((step) => `<li>${escapeHtml(step)}</li>`).join("")}</ol>`)}
      ${customizationSection(machine)}
      ${endScreenSection(machine)}
      ${hamariSection(machine)}
      ${analysisSections(machine)}
      ${isSlot ? "" : payoutTable("초기 당첨 배분", machine.payouts.initial)}
      ${!isSlot && Array.isArray(machine.payouts.climax) ? payoutTable("CLIMAX 배분", machine.payouts.climax) : ""}
      ${isSlot ? "" : payoutTable(Array.isArray(machine.payouts.modeB) ? "RUSH 모드 A 배분" : "RUSH 배분", machine.payouts.rush)}
      ${!isSlot && Array.isArray(machine.payouts.modeB) ? payoutTable("RUSH 모드 B 배분", machine.payouts.modeB) : ""}
      ${!isSlot && Array.isArray(machine.payouts.ultimateDrive) ? payoutTable("ULTIMATE DRIVE 배분", machine.payouts.ultimateDrive) : ""}
      ${!isSlot && Array.isArray(machine.payouts.extraTables) ? machine.payouts.extraTables.map((table) => payoutTable(table.title, table.items)).join("") : ""}
      ${foldSection("확인 출처", `
        <ul class="source-list">
          ${machine.sources.map((source) => `
            <li><a href="${escapeHtml(source.url)}" target="_blank" rel="noreferrer noopener">
              <b>${escapeHtml(source.title)}</b><span>${source.type === "official" ? "공식 ↗" : "보조 ↗"}</span>
            </a></li>
          `).join("")}
        </ul>
      `)}
      ${reviewFields.length ? `
        <div class="review-box">
          <strong>데이터 검토 안내</strong><br>
          다음 항목은 공개 전 원문과 재확인이 필요합니다: ${escapeHtml(reviewFields.join(", "))}
        </div>
      ` : ""}
      <button class="detail-ai-button" type="button" data-ask-machine="${escapeHtml(machine.id)}">
        <span>✦</span> 이 기종을 Gemini에게 질문하기
      </button>
    </div>
  `;
}

function openMachine(machineId, updateUrl = true) {
  const machine = state.machines.find((item) => item.id === machineId);
  if (!machine) return;
  renderDetail(machine);
  if (!elements.machineDialog.open) elements.machineDialog.showModal();
  if (updateUrl) {
    const url = new URL(window.location.href);
    url.searchParams.set("machine", machine.id);
    history.pushState({ machine: machine.id }, "", url);
  }
}

function closeMachine(updateUrl = true) {
  if (elements.machineDialog.open) elements.machineDialog.close();
  if (updateUrl) {
    const url = new URL(window.location.href);
    url.searchParams.delete("machine");
    history.pushState({}, "", url);
  }
}

// 추천: 종류 → 당첨 무게(확률 분모 min 이상 max 미만) → 중시하는 값이 큰 순서.
const RECOMMEND_TYPES = {
  pachinko: {
    label: "파칭코",
    weightTitle: "당첨 확률",
    weights: [
      { id: "light", label: "가볍게 (1/130 미만)", min: 0, max: 130 },
      { id: "mid", label: "중간 (1/130~1/250)", min: 130, max: 250 },
      { id: "heavy", label: "한방 (1/250 이상)", min: 250, max: Infinity }
    ],
    denominator: hitDenominator,
    summary: (machine) => `당첨 확률 1/${hitDenominator(machine)}`,
    focuses: [
      { id: "entry", label: "RUSH 돌입률", value: rushEntryRate, text: (machine) => `RUSH 돌입률 ${rushEntryRate(machine)}%` },
      { id: "continue", label: "계속률", value: (machine) => machine.rush.continuationRatePercent, text: (machine) => `계속률 ${machine.rush.continuationRatePercent}%` },
      { id: "new", label: "최신 기종", value: (machine) => Date.parse(machine.releaseDate), text: (machine) => `${machine.releaseDate.replaceAll("-", ".")} 도입` }
    ]
  },
  slot: {
    label: "슬롯",
    weightTitle: "AT 초당첨 확률",
    weights: [
      { id: "light", label: "가볍게 (1/350 미만)", min: 0, max: 350 },
      { id: "mid", label: "중간 (1/350~1/400)", min: 350, max: 400 },
      { id: "heavy", label: "무겁게 (1/400 이상)", min: 400, max: Infinity }
    ],
    denominator: (machine) => Number(lowestSetting(machine)?.atProbability?.split("1/")[1]?.replaceAll(",", "")) || null,
    summary: (machine) => `설정${lowestSetting(machine).setting} AT ${lowestSetting(machine).atProbability}`,
    focuses: [
      { id: "payout", label: "설정6 기계할", value: (machine) => parseFloat(machine.settings.at(-1)?.payoutRate), text: (machine) => `설정${machine.settings.at(-1).setting} 기계할 ${machine.settings.at(-1).payoutRate}` },
      { id: "base", label: "오래 돌리기 (베이스)", value: baseGamesNumber, text: (machine) => `1,000엔당 약 ${baseGamesNumber(machine)}G` },
      { id: "new", label: "최신 기종", value: (machine) => Date.parse(machine.releaseDate), text: (machine) => `${machine.releaseDate.replaceAll("-", ".")} 도입` }
    ]
  }
};

const recommendChoice = { type: null, weight: null, focus: null, page: 0 };

function recommendCandidates() {
  const config = RECOMMEND_TYPES[recommendChoice.type];
  const weight = config?.weights.find((item) => item.id === recommendChoice.weight);
  const focus = config?.focuses.find((item) => item.id === recommendChoice.focus);
  if (!weight || !focus) return null;
  return state.machines
    .filter((machine) => {
      const denominator = machine.machineType === recommendChoice.type && config.denominator(machine);
      return denominator && denominator >= weight.min && denominator < weight.max && Number.isFinite(focus.value(machine));
    })
    .sort((a, b) => focus.value(b) - focus.value(a));
}

function recommendGroup(field, title, options) {
  const buttons = options.map(({ id, label }) => `
    <button class="filter-pill ${recommendChoice[field] === id ? "is-active" : ""}" type="button"
      data-field="${field}" data-value="${id}" aria-pressed="${recommendChoice[field] === id}">${label}</button>
  `).join("");
  return `<div class="recommend-group" role="group" aria-label="${title}"><p>${title}</p><div>${buttons}</div></div>`;
}

function recommendResults() {
  const candidates = recommendCandidates();
  if (!candidates) return `<p class="recommend-note">세 가지를 모두 고르면 3대를 추천합니다.</p>`;
  if (!candidates.length) return `<p class="recommend-note">조건에 맞는 기종이 없습니다.</p>`;
  const config = RECOMMEND_TYPES[recommendChoice.type];
  const focus = config.focuses.find((item) => item.id === recommendChoice.focus);
  const start = recommendChoice.page * 3;
  const picks = candidates.slice(start, start + 3);
  const items = picks.map((machine) => `
    <button class="recommend-item" type="button" data-recommend-machine="${escapeHtml(machine.id)}">
      <img src="./assets/images/thumbs/${escapeHtml(machine.id)}.webp" alt="" loading="lazy">
      <span><b>${escapeHtml(machine.nameKo)}</b><small>${escapeHtml(focus.text(machine))} · ${escapeHtml(config.summary(machine))}</small></span>
    </button>
  `).join("");
  const more = candidates.length > 3 ? `<button class="filter-pill" type="button" data-recommend-next>다시 추천</button>` : "";
  return `
    <div class="recommend-list">${items}</div>
    <div class="recommend-foot"><span>조건에 맞는 ${candidates.length}대 중 ${start + 1}~${start + picks.length}번째</span>${more}</div>
    <p class="recommend-note">공개 수치를 조건에 맞춰 정렬한 결과이며 당첨이나 수익을 보장하지 않습니다.</p>
  `;
}

function renderRecommend() {
  const config = RECOMMEND_TYPES[recommendChoice.type];
  const types = Object.entries(RECOMMEND_TYPES).map(([id, { label }]) => ({ id, label }));
  elements.recommendBody.innerHTML = recommendGroup("type", "① 종류", types)
    + (config ? recommendGroup("weight", `② ${config.weightTitle}`, config.weights)
      + recommendGroup("focus", "③ 중시하는 것", config.focuses) : "")
    + recommendResults();
}

function openRecommend() {
  if (!state.machines.length) return;
  renderRecommend();
  if (!elements.recommendDialog.open) elements.recommendDialog.showModal();
}

function handleRecommendClick(event) {
  const button = event.target.closest("button");
  if (!button) return;
  const { field, value, recommendMachine } = button.dataset;
  if (recommendMachine) {
    openMachine(recommendMachine);
    return;
  }
  if (field) {
    if (field === "type" && recommendChoice.type !== value) Object.assign(recommendChoice, { weight: null, focus: null });
    recommendChoice[field] = value;
    recommendChoice.page = 0;
  } else {
    recommendChoice.page = (recommendChoice.page + 1) % Math.ceil(recommendCandidates().length / 3);
  }
  renderRecommend();
  const selector = field ? `[data-field="${field}"][data-value="${value}"]` : "[data-recommend-next]";
  elements.recommendBody.querySelector(selector)?.focus();
}

function populateAIMachines(selectedId) {
  const currentValue = selectedId || elements.aiMachineSelect.value || state.machines[0]?.id;
  elements.aiMachineSelect.innerHTML = state.machines.map((machine) => `
    <option value="${escapeHtml(machine.id)}" ${machine.id === currentValue ? "selected" : ""}>
      ${escapeHtml(machine.nameKo)}
    </option>
  `).join("");
}

function openAI(machineId) {
  if (!state.machines.length) return;
  populateAIMachines(machineId);
  const isLive = AI_CONFIG.mode === "live" && Boolean(AI_CONFIG.endpoint);
  elements.aiModeBadge.textContent = isLive ? "Gemini 연결" : "테스트 모드";
  elements.aiModeBadge.classList.toggle("is-live", isLive);
  elements.aiError.hidden = true;
  if (!elements.aiDialog.open) elements.aiDialog.showModal();
  window.setTimeout(() => elements.aiQuestion.focus(), 50);
}

function selectedAIMachine() {
  return state.machines.find((machine) => machine.id === elements.aiMachineSelect.value) || state.machines[0];
}

function appendAIMessage(role, text, label) {
  const message = document.createElement("div");
  message.className = `ai-message ${role}`;

  const avatar = document.createElement("span");
  avatar.className = "ai-avatar";
  avatar.textContent = role === "user" ? "나" : "✦";

  const content = document.createElement("div");
  const name = document.createElement("b");
  name.textContent = label || (role === "user" ? "질문" : "Gemini 스펙 도우미");
  const paragraph = document.createElement("p");
  paragraph.textContent = text;
  content.append(name, paragraph);
  message.append(avatar, content);
  elements.aiMessages.append(message);
  elements.aiMessages.scrollTop = elements.aiMessages.scrollHeight;
  return message;
}

function appendPendingMessage() {
  const message = document.createElement("div");
  message.className = "ai-message assistant pending";
  message.innerHTML = '<span class="ai-avatar">✦</span><div><b>답변 작성 중</b><p><i></i><i></i><i></i></p></div>';
  elements.aiMessages.append(message);
  elements.aiMessages.scrollTop = elements.aiMessages.scrollHeight;
  return message;
}

function buildMockAnswer(machine) {
  if (machine.machineType === "slot") {
    const settings = machine.settings || [];
    const settingOne = settings[0];
    const settingSix = settings[settings.length - 1];
    const flow = machine.gameFlow.slice(0, 4).map((step, index) => `${index + 1}. ${step}`).join("\n");
    return `[연결 전 테스트 응답]\n${machine.nameKo}은 ${machine.slot?.type || "AT 슬롯"}입니다. 설정1 AT 초당첨은 ${settingOne?.atProbability || "—"}, 설정6 기계할은 ${settingSix?.payoutRate || "—"}, AT 순증은 ${machine.slot?.netIncrease || "—"}입니다.\n\n${flow}`;
  }
  const entry = valueOrDash(machine.rush.totalEntryRatePercent ?? machine.rush.entryRatePercent, "%");
  const continuation = valueOrDash(machine.rush.continuationRatePercent, "%");
  const flow = machine.gameFlow.slice(0, 3).map((step, index) => `${index + 1}. ${step}`).join("\n");
  const reviewNotice = machine.verification.needsReviewFields.length
    ? "\n\n주의: 일부 배분·표기는 공개 전 원문 재확인이 필요한 초안입니다."
    : "";
  return `[연결 전 테스트 응답]\n${machine.nameKo}의 기본 확률은 ${valueOrDash(machine.probabilities.base)}이며, RUSH 진입률은 ${entry}, 계속률은 ${continuation}입니다.\n\n${flow}${reviewNotice}`;
}

async function requestAI(question, machine) {
  if (AI_CONFIG.mode !== "live" || !AI_CONFIG.endpoint) {
    await new Promise((resolve) => window.setTimeout(resolve, 450));
    return buildMockAnswer(machine);
  }

  const response = await fetch(AI_CONFIG.endpoint, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ question, machine })
  });
  const result = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(result.error || "Gemini 요청에 실패했습니다.");
  if (!result.answer) throw new Error("Gemini 응답이 비어 있습니다.");
  return result.answer;
}

function setAIBusy(isBusy) {
  state.aiBusy = isBusy;
  elements.aiSubmit.disabled = isBusy;
  elements.aiQuestion.disabled = isBusy;
  elements.aiMachineSelect.disabled = isBusy;
  elements.aiSubmit.textContent = isBusy ? "답변 중…" : "질문하기";
}

async function submitAIQuestion(question) {
  const normalizedQuestion = question.trim();
  if (!normalizedQuestion || state.aiBusy) return;
  if (normalizedQuestion.length > 500) {
    elements.aiError.textContent = "질문은 500자 이하로 입력해 주세요.";
    elements.aiError.hidden = false;
    return;
  }
  if (AI_CONFIG.mode === "live" && Date.now() - state.lastAIRequestAt < 3000) {
    elements.aiError.textContent = "잠시 후 다시 질문해 주세요.";
    elements.aiError.hidden = false;
    return;
  }

  const machine = selectedAIMachine();
  elements.aiError.hidden = true;
  appendAIMessage("user", normalizedQuestion, machine.nameKo);
  elements.aiQuestion.value = "";
  elements.aiCharacterCount.textContent = "0";
  setAIBusy(true);
  const pending = appendPendingMessage();

  try {
    state.lastAIRequestAt = Date.now();
    const answer = await requestAI(normalizedQuestion, machine);
    pending.remove();
    appendAIMessage("assistant", answer);
  } catch (error) {
    pending.remove();
    elements.aiError.textContent = error.message || "답변을 가져오지 못했습니다.";
    elements.aiError.hidden = false;
  } finally {
    setAIBusy(false);
    elements.aiQuestion.focus();
  }
}

async function loadMachines() {
  try {
    const indexResponses = await Promise.all(DATA_SOURCES.map((source) => fetch(`${source.root}/index.json`)));
    if (indexResponses.some((response) => !response.ok)) throw new Error("machine index response failed");
    const indexes = await Promise.all(indexResponses.map((response) => response.json()));
    const entries = indexes.flatMap((index, indexPosition) => index.machines.map((machine) => ({
      ...machine,
      root: DATA_SOURCES[indexPosition].root
    })));
    const machineResponses = await Promise.all(entries.map(({ root, file }) => fetch(`${root}/${file}`)));
    if (machineResponses.some((response) => !response.ok)) throw new Error("machine data response failed");
    const machines = await Promise.all(machineResponses.map((response) => response.json()));
    state.machines = machines.sort((a, b) => b.releaseDate.localeCompare(a.releaseDate));
    renderCategoryFilters();
    renderYearFilters();
    renderMachines();
    populateAIMachines();

    const initialMachine = new URLSearchParams(window.location.search).get("machine");
    if (initialMachine) openMachine(initialMachine, false);
  } catch (error) {
    console.error(error);
    elements.list.setAttribute("aria-busy", "false");
    elements.list.innerHTML = `
      <div class="empty-state" style="display:block;grid-column:1/-1">
        <h3>기종 데이터를 불러오지 못했습니다</h3>
        <p>정적 서버로 실행했는지 확인한 뒤 새로고침해 주세요.</p>
      </div>
    `;
  }
}

elements.searchForm.addEventListener("submit", (event) => {
  event.preventDefault();
  state.query = elements.search.value;
  renderMachines();
  document.querySelector("#explore").scrollIntoView({ behavior: "smooth" });
});

elements.search.addEventListener("input", () => {
  state.query = elements.search.value;
  renderMachines();
});

elements.yearFilters.addEventListener("click", (event) => {
  const button = event.target.closest("[data-year]");
  if (!button) return;
  state.year = button.dataset.year;
  renderYearFilters();
  renderMachines();
});

elements.categoryFilters.addEventListener("click", (event) => {
  const button = event.target.closest("[data-category]");
  if (!button) return;
  state.category = button.dataset.category;
  if (state.category !== "pachinko") state.odds = "all";
  if (state.category !== "slot") Object.assign(state, { net: "all", coin: "all" });
  renderCategoryFilters();
  renderOddsFilters();
  renderSlotFilters();
  renderMachines();
});

elements.slotFilters.addEventListener("click", (event) => {
  const button = event.target.closest("[data-slot-filter]");
  if (!button) return;
  const { slotFilter, value } = button.dataset;
  state[slotFilter] = value;
  renderSlotFilters();
  renderMachines();
  elements.slotFilters.querySelector(`[data-slot-filter="${slotFilter}"][data-value="${value}"]`)?.focus();
});

elements.oddsFilters.addEventListener("click", (event) => {
  const button = event.target.closest("[data-odds]");
  if (!button) return;
  state.odds = button.dataset.odds;
  renderOddsFilters();
  renderMachines();
});

elements.statusFilter.addEventListener("change", () => {
  state.status = elements.statusFilter.value;
  renderMachines();
});

elements.list.addEventListener("click", (event) => {
  const toggle = event.target.closest("[data-toggle-more]");
  if (toggle) {
    const card = toggle.closest("[data-machine-id]");
    const panel = card.querySelector(".card-more-panel");
    const willOpen = panel.dataset.open !== "true";
    panel.dataset.open = String(willOpen);
    toggle.setAttribute("aria-expanded", String(willOpen));
    toggle.querySelector("span").textContent = willOpen ? "접기" : "더보기";
    if (willOpen) state.expanded.add(card.dataset.machineId);
    else state.expanded.delete(card.dataset.machineId);
    return;
  }
  const opener = event.target.closest("[data-open-machine]");
  if (opener) openMachine(opener.dataset.openMachine);
});

document.querySelectorAll("[data-clear], #clear-search").forEach((button) => {
  button.addEventListener("click", resetFilters);
});

document.querySelector("[data-close-dialog]").addEventListener("click", () => closeMachine());
elements.machineDialog.addEventListener("click", (event) => {
  if (event.target === elements.machineDialog) closeMachine();
});
elements.machineDialog.addEventListener("cancel", (event) => {
  event.preventDefault();
  closeMachine();
});

elements.dialogContent.addEventListener("click", (event) => {
  const button = event.target.closest("[data-ask-machine]");
  if (!button) return;
  closeMachine();
  openAI(button.dataset.askMachine);
});

document.querySelector("[data-open-recommend]").addEventListener("click", openRecommend);
document.querySelector("[data-close-recommend]").addEventListener("click", () => elements.recommendDialog.close());
elements.recommendDialog.addEventListener("click", (event) => {
  if (event.target === elements.recommendDialog) elements.recommendDialog.close();
});
elements.recommendBody.addEventListener("click", handleRecommendClick);

document.querySelectorAll("[data-open-ai]").forEach((button) => {
  button.addEventListener("click", () => openAI());
});
document.querySelector("[data-close-ai]").addEventListener("click", () => elements.aiDialog.close());
elements.aiDialog.addEventListener("click", (event) => {
  if (event.target === elements.aiDialog) elements.aiDialog.close();
});
elements.aiQuestion.addEventListener("input", () => {
  elements.aiCharacterCount.textContent = elements.aiQuestion.value.length;
});
elements.aiQuestion.addEventListener("keydown", (event) => {
  if (event.key === "Enter" && !event.shiftKey) {
    event.preventDefault();
    elements.aiForm.requestSubmit();
  }
});
elements.aiForm.addEventListener("submit", (event) => {
  event.preventDefault();
  submitAIQuestion(elements.aiQuestion.value);
});
document.querySelectorAll("[data-ai-prompt]").forEach((button) => {
  button.addEventListener("click", () => submitAIQuestion(button.dataset.aiPrompt));
});

function preventInAppInputZoom() {
  const userAgent = navigator.userAgent;
  const isIOS = /iPad|iPhone|iPod/.test(userAgent)
    || (navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1);
  const isSafari = /Safari/.test(userAgent)
    && !/CriOS|FxiOS|EdgiOS|OPiOS|GSA|DuckDuckGo|Instagram|FBAN|FBAV|KAKAOTALK|NAVER/.test(userAgent);
  const viewport = document.querySelector('meta[name="viewport"]');
  if (!isIOS || isSafari || !viewport) return;

  const defaultContent = viewport.getAttribute("content");
  const lockedContent = `${defaultContent}, maximum-scale=1`;
  const lockZoom = () => viewport.setAttribute("content", lockedContent);
  const restoreZoom = () => window.setTimeout(() => {
    viewport.setAttribute("content", defaultContent);
  }, 250);

  elements.aiQuestion.addEventListener("touchstart", lockZoom, { passive: true });
  elements.aiQuestion.addEventListener("focus", lockZoom);
  elements.aiQuestion.addEventListener("blur", restoreZoom);
}

window.addEventListener("popstate", () => {
  const machineId = new URLSearchParams(window.location.search).get("machine");
  if (machineId) openMachine(machineId, false);
  else closeMachine(false);
});

const THEME_KEY = "pachi-theme";
const THEME_MODES = ["auto", "light", "dark"];
const THEME_LABELS = { auto: "자동", light: "라이트", dark: "다크" };

function readThemeMode() {
  try {
    const saved = localStorage.getItem(THEME_KEY);
    return THEME_MODES.includes(saved) ? saved : "auto";
  } catch (error) {
    return "auto";
  }
}

function applyThemeMode(mode) {
  const root = document.documentElement;
  if (mode === "auto") delete root.dataset.theme;
  else root.dataset.theme = mode;
  const button = document.querySelector("[data-theme-toggle]");
  if (!button) return;
  button.dataset.mode = mode;
  button.setAttribute("aria-label", `테마: ${THEME_LABELS[mode]} (클릭하여 변경)`);
  button.title = `테마: ${THEME_LABELS[mode]}`;
}

applyThemeMode(readThemeMode());
document.querySelector("[data-theme-toggle]")?.addEventListener("click", () => {
  const next = THEME_MODES[(THEME_MODES.indexOf(readThemeMode()) + 1) % THEME_MODES.length];
  try { localStorage.setItem(THEME_KEY, next); } catch (error) { /* 저장 불가 환경에서는 이번 방문에만 적용 */ }
  applyThemeMode(next);
});

preventInAppInputZoom();
loadMachines();
