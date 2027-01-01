import test from 'node:test';
import assert from 'node:assert/strict';
import {
  isExercise,
  normalizeUrl,
  splitItems,
} from '../portfolio/exercises.mjs';
import { readFile } from 'node:fs/promises';

test('the shared exercise file starts with the three exercises in priority order', async () => {
  const exercises = JSON.parse(await readFile(new URL('../portfolio/exercises.json', import.meta.url), 'utf8'));
  assert.deepEqual(
    exercises.map(({ id }) => id),
    ['travel-weather-planner', 'multi-tier-copilot', 'idea-to-merge'],
  );
  assert.equal(exercises[0].url, 'https://github.com/gaby-lingtech/code-sandbox/blob/3a2cbb02627319f1dabd383a4932fd6aa4a8c01b/free-code-camp/travel_weather_planner.py');
});

test('normalizes valid web links and rejects unsafe or malformed URLs', () => {
  assert.equal(normalizeUrl('github.com/gaby-lingtech'), 'https://github.com/gaby-lingtech');
  assert.equal(normalizeUrl('http://example.com'), 'http://example.com/');
  assert.equal(normalizeUrl('javascript:alert(1)'), null);
  assert.equal(normalizeUrl('not a url'), null);
});

test('splits comma-separated metadata, trims whitespace, and removes duplicates', () => {
  assert.deepEqual(splitItems(' Python, JavaScript, Python, , '), ['Python', 'JavaScript']);
});

test('accepts valid exercise records and rejects malformed or unsafe values', () => {
  const custom = {
    id: 'my-exercise',
    title: 'Mi ejercicio',
    url: 'example.com/task',
    tools: ['Editor'],
    languages: ['Python'],
    skills: ['Condicionales'],
  };
  assert.equal(isExercise(custom), true);
  assert.equal(isExercise({ ...custom, url: 'javascript:alert(1)' }), false);
  assert.equal(isExercise({ ...custom, skills: [] }), false);
  assert.equal(isExercise(null), false);
});
