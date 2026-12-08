import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { resolve, join, relative, sep } from 'node:path';
import { pathToFileURL } from 'node:url';

const categories = [
  ['pachinko', 'pachinko'],
  ['slots', 'slot'],
];

export function validateMachineData(root) {
  const errors = [];
  const warnings = [];
  let count = 0;
  const dist = resolve(root, 'dist');

  function readJson(file) {
    try {
      return JSON.parse(readFileSync(file, 'utf8'));
    } catch (error) {
      errors.push(`${relative(root, file)}: JSON을 읽을 수 없음 (${error.message})`);
      return null;
    }
  }

  function checkAsset(url, label) {
    if (typeof url !== 'string' || !url.startsWith('./assets/')) return;
    const target = resolve(dist, url);
    if (!target.startsWith(`${dist}${sep}`) || !existsSync(target)) {
      errors.push(`${label}: 이미지 파일 없음 또는 dist 밖 경로: ${url}`);
    }
  }

  function walkAssets(value, label) {
    if (!value || typeof value !== 'object') return;
    if ('url' in value) checkAsset(value.url, `${label}.url`);
    for (const [key, child] of Object.entries(value)) {
      if (key !== 'url') walkAssets(child, `${label}.${key}`);
    }
  }

  function checkDistribution(rows, label) {
    if (!Array.isArray(rows)) {
      errors.push(`${label}: 배열이어야 함`);
      return;
    }
    if (rows.length === 0) return;
    const rates = rows.map((row) => row?.ratePercent);
    if (rates.some((rate) => typeof rate !== 'number' || !Number.isFinite(rate) || rate < 0 || rate > 100)) {
      errors.push(`${label}: ratePercent는 0~100의 숫자여야 함`);
      return;
    }
    const sum = rates.reduce((total, rate) => total + rate, 0);
    if (Math.abs(sum - 100) > 0.11) errors.push(`${label}: 배분 합계 ${sum}% (100% 필요)`);
  }

  for (const [directory, machineType] of categories) {
    const dataDir = join(dist, 'data', directory);
    const index = readJson(join(dataDir, 'index.json'));
    if (!index) continue;
    if (index.category !== machineType) {
      errors.push(`${directory}/index.json: category 불일치`);
    }
    if (!Array.isArray(index.machines)) {
      errors.push(`${directory}/index.json: machines 배열 없음`);
      continue;
    }
    const seen = new Set();
    const indexedFiles = new Set();
    for (const entry of index.machines) {
      if (!entry || typeof entry.id !== 'string' || !/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(entry.id)) {
        errors.push(`${directory}/index.json: 유효하지 않은 id: ${entry?.id}`);
        continue;
      }
      const label = `${directory}/${entry.id}`;
      if (seen.has(entry.id)) errors.push(`${label}: index id 중복`);
      seen.add(entry.id);
      if (entry.file !== `${entry.id}.json`) {
        errors.push(`${label}: file은 ${entry.id}.json이어야 함`);
        continue;
      }
      indexedFiles.add(entry.file);
      const machine = readJson(join(dataDir, entry.file));
      if (!machine) continue;
      count++;
      if (machine.id !== entry.id) errors.push(`${label}: 기종 id가 index와 다름`);
      if (machine.machineType !== machineType) errors.push(`${label}: machineType 불일치`);
      if (machine.releaseDate !== entry.releaseDate) errors.push(`${label}: releaseDate가 index와 다름`);

      const payouts = machine.payouts;
      if (!payouts || typeof payouts !== 'object' || Array.isArray(payouts)) {
        errors.push(`${label}: payouts 객체 없음`);
      } else {
        for (const [key, value] of Object.entries(payouts)) {
          if (key === 'basis') continue;
          if (key === 'extraTables') {
            if (!Array.isArray(value)) errors.push(`${label}.payouts.extraTables: 배열이어야 함`);
            else value.forEach((table, i) => checkDistribution(table?.items, `${label}.payouts.extraTables[${i}].items`));
          } else checkDistribution(value, `${label}.payouts.${key}`);
        }
      }

      for (const [i, chart] of (machine.visualGuide?.distributionCharts || []).entries()) {
        const rows = payouts?.[chart?.source];
        if (!Array.isArray(rows) || rows.length === 0) {
          errors.push(`${label}.visualGuide.distributionCharts[${i}]: 존재하는 비어 있지 않은 payouts 배열을 참조해야 함`);
        }
      }
      walkAssets(machine.visualGuide, `${label}.visualGuide`);
      const custom = machine.customization;
      walkAssets(custom?.images, `${label}.customization.images`);
      if (custom?.stats !== undefined) {
        const tables = Array.isArray(custom.stats) && custom.stats.every((table) => table?.caption
          && Array.isArray(table.columns) && Array.isArray(table.rows) && table.rows.length > 0
          && table.rows.every((row) => Array.isArray(row) && row.length === table.columns.length));
        if (!tables || !(custom.statsSource?.title && custom.statsSource?.url)) {
          errors.push(`${label}.customization.stats: caption·columns·rows(열 수 일치)와 statsSource 필요`);
        }
      }
      if (custom?.images?.length && !(custom.imageCredit?.title && custom.imageCredit?.url)) {
        errors.push(`${label}.customization: images를 쓰면 imageCredit(title·url) 필요`);
      }
      if (custom !== undefined) {
        const filled = (value) => typeof value === 'string' && value.trim() !== '';
        const valid = Array.isArray(custom.groups) && custom.groups.length > 0
          && custom.groups.every((group) => filled(group?.state) && Array.isArray(group.items) && group.items.length > 0
            && group.items.every((item) => filled(item?.name)))
          && Array.isArray(custom.sources) && custom.sources.length > 0
          && custom.sources.every((source) => filled(source?.title) && filled(source?.url))
          && filled(custom.checkedAt);
        if (!valid) errors.push(`${label}.customization: groups(state·items·name)·sources·checkedAt 필요`);
      } else if (machineType === 'pachinko') {
        warnings.push(`${label}: 연출 커스텀(customization) 없음`);
      }
      const screens = machine.endScreens;
      if (screens !== undefined) {
        walkAssets(screens.groups, `${label}.endScreens.groups`);
        const valid = Array.isArray(screens.groups) && screens.groups.length > 0
          && screens.groups.every((group) => group?.title && (group.tables?.length || group.images?.length)
            && (group.tables || []).every((table) => table?.caption && Array.isArray(table.columns) && table.rows?.length > 0
              && table.rows.every((row) => Array.isArray(row) && row.length === table.columns.length)))
          && screens.source?.title && screens.source?.url && screens.checkedAt;
        if (!valid) errors.push(`${label}.endScreens: groups(title·tables 열 수 일치 또는 images)·source·checkedAt 필요`);
      } else if (machineType === 'slot') {
        warnings.push(`${label}: 종료 화면 시사(endScreens) 없음`);
      }
      for (const field of ['keyStats', 'steps']) {
        const length = machine.visualGuide?.[field]?.length;
        if (length !== undefined && length !== 3) warnings.push(`${label}: ${field} ${length}개 (권장 3개)`);
      }
    }
    try {
      for (const file of readdirSync(dataDir).filter((name) => name.endsWith('.json') && name !== 'index.json')) {
        if (!indexedFiles.has(file)) errors.push(`${directory}/${file}: index에 등록되지 않음`);
      }
    } catch (error) {
      errors.push(`${directory}: 파일 목록을 읽을 수 없음 (${error.message})`);
    }
  }
  return { errors, warnings, count };
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  const root = resolve(process.argv[2] || '.');
  const { errors, warnings, count } = validateMachineData(root);
  for (const warning of warnings) console.warn(`권장: ${warning}`);
  for (const error of errors) console.error(`오류: ${error}`);
  console.log(`기종 데이터 검사: ${count}건, 오류 ${errors.length}건, 권장사항 ${warnings.length}건`);
  if (errors.length) process.exitCode = 1;
}
