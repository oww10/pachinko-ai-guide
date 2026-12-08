import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { validateMachineData } from '../scripts/validate-machine-data.mjs';

function fixture(run) {
  const root = mkdtempSync(join(tmpdir(), 'pachispec-data-'));
  const dataDir = join(root, 'dist', 'data', 'pachinko');
  const slotDir = join(root, 'dist', 'data', 'slots');
  const assetDir = join(root, 'dist', 'assets');
  mkdirSync(dataDir, { recursive: true });
  mkdirSync(slotDir, { recursive: true });
  mkdirSync(assetDir);
  writeFileSync(join(assetDir, 'machine.png'), 'image fixture');
  const entry = { id: 'p-example', file: 'p-example.json', releaseDate: '2026-01-01' };
  const index = { category: 'pachinko', machines: [entry] };
  const machine = {
    id: entry.id,
    machineType: 'pachinko',
    releaseDate: entry.releaseDate,
    payouts: { initial: [{ ratePercent: 60 }, { ratePercent: 40 }], rush: [] },
    visualGuide: {
      mainImage: { url: './assets/machine.png' },
      distributionCharts: [{ source: 'initial' }],
      keyStats: [{}, {}, {}],
      steps: [{}, {}, {}],
    },
    customization: {
      groups: [{ state: '통상시', items: [{ name: '선읽기 찬스' }] }],
      sources: [{ title: 'source', url: 'https://example.com' }],
      checkedAt: '2026-01-01',
    },
  };
  const save = () => {
    writeFileSync(join(dataDir, 'index.json'), JSON.stringify(index));
    writeFileSync(join(dataDir, entry.file), JSON.stringify(machine));
    writeFileSync(join(slotDir, 'index.json'), JSON.stringify({ category: 'slot', machines: [] }));
  };
  try {
    save();
    run({ root, index, machine, save });
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
}

test('valid indexed machine passes, including an empty unpublished payout', () => {
  fixture(({ root }) => {
    const result = validateMachineData(root);
    assert.deepEqual(result, { errors: [], warnings: [], count: 1 });
  });
});

test('broken index identity, payout sum, chart source and local image are errors', () => {
  fixture(({ root, index, machine, save }) => {
    index.machines.push({ ...index.machines[0] });
    machine.releaseDate = '2026-02-01';
    machine.payouts.initial[0].ratePercent = 50;
    machine.visualGuide.distributionCharts[0].source = 'missing';
    machine.visualGuide.mainImage.url = './assets/absent.png';
    save();
    const { errors } = validateMachineData(root);
    for (const expected of ['id 중복', 'releaseDate', '배분 합계', 'payouts 배열', '이미지 파일 없음']) {
      assert.ok(errors.some((error) => error.includes(expected)), expected);
    }
  });
});

test('three-card convention is advisory for existing machines', () => {
  fixture(({ root, machine, save }) => {
    machine.visualGuide.steps.pop();
    save();
    const result = validateMachineData(root);
    assert.deepEqual(result.errors, []);
    assert.match(result.warnings.join('\n'), /steps 2개/);
  });
});

test('missing pachinko customization is advisory, a malformed one is an error', () => {
  fixture(({ root, machine, save }) => {
    machine.customization.groups[0].items = [];
    save();
    assert.match(validateMachineData(root).errors.join('\n'), /customization/);
    delete machine.customization;
    save();
    const result = validateMachineData(root);
    assert.deepEqual(result.errors, []);
    assert.match(result.warnings.join('\n'), /연출 커스텀/);
  });
});

test('end screen tables must match their column count', () => {
  fixture(({ root, machine, save }) => {
    machine.endScreens = {
      groups: [{ title: 'AT 종료 화면', tables: [{ caption: '시사', columns: ['화면', '시사'], rows: [['A']] }] }],
      source: { title: 'source', url: 'https://example.com' },
      checkedAt: '2026-01-01',
    };
    save();
    assert.match(validateMachineData(root).errors.join('\n'), /endScreens/);
    machine.endScreens.groups[0].tables[0].rows = [['A', '기본']];
    save();
    assert.deepEqual(validateMachineData(root).errors, []);
  });
});
