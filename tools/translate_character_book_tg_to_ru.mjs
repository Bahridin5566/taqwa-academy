import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const targetLanguage = process.argv[2] ?? 'ru';
if (!['ru', 'uz', 'en'].includes(targetLanguage)) throw new Error(`Unsupported target language: ${targetLanguage}`);
const sourceDir = path.join(root, 'assets', 'book', 'chapters');
const outputDir = path.join(root, 'content_inbox', 'books');
const outputFile = path.join(outputDir, `encyclopedia_islamic_character_${targetLanguage}_draft.json`);
const cacheFile = path.join(outputDir, `.tg_${targetLanguage}_translation_cache.json`);
fs.mkdirSync(outputDir, { recursive: true });

const cache = fs.existsSync(cacheFile) ? JSON.parse(fs.readFileSync(cacheFile, 'utf8')) : {};
const delay = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
let activeRequests = 0;
const waiters = [];
async function acquire() {
  if (activeRequests >= 6) await new Promise((resolve) => waiters.push(resolve));
  activeRequests += 1;
}
function release() {
  activeRequests -= 1;
  waiters.shift()?.();
}

async function translateText(value) {
  if (!value || !/[А-Яа-яЁёӢӣӮӯҚқҒғҲҳҶҷ]/u.test(value)) return value;
  if (cache[value]) return cache[value];
  const chunks = [];
  let rest = value;
  while (rest.length > 3500) {
    let cut = rest.lastIndexOf('\n', 3500);
    if (cut < 1000) cut = rest.lastIndexOf('. ', 3500) + 1;
    if (cut < 1000) cut = 3500;
    chunks.push(rest.slice(0, cut));
    rest = rest.slice(cut);
  }
  chunks.push(rest);
  const translated = [];
  for (const chunk of chunks) {
    let lastError;
    for (let attempt = 1; attempt <= 5; attempt += 1) {
      try {
        await acquire();
        const url = new URL('https://translate.googleapis.com/translate_a/single');
        url.searchParams.set('client', 'gtx');
        url.searchParams.set('sl', 'tg');
        url.searchParams.set('tl', targetLanguage);
        url.searchParams.set('dt', 't');
        url.searchParams.set('q', chunk);
        const response = await fetch(url, { headers: { 'User-Agent': 'Taqwa-Academy-editorial-translation/1.0' } });
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        const data = await response.json();
        translated.push(data[0].map((part) => part[0]).join(''));
        release();
        lastError = null;
        break;
      } catch (error) {
        if (activeRequests > 0) release();
        lastError = error;
        await delay(attempt * 1200);
      }
    }
    if (lastError) throw lastError;
  }
  cache[value] = translated.join('');
  if (Object.keys(cache).length % 20 === 0) fs.writeFileSync(cacheFile, JSON.stringify(cache, null, 2), 'utf8');
  return cache[value];
}

async function translateNode(node, key = '') {
  if (typeof node === 'string') {
    if (['id', 'type', 'arabicTitle'].includes(key)) return node;
    return translateText(node);
  }
  if (Array.isArray(node)) {
    return Promise.all(node.map((item) => translateNode(item, key)));
  }
  if (node && typeof node === 'object') {
    const entries = await Promise.all(Object.entries(node).map(async ([childKey, value]) => [childKey, await translateNode(value, childKey)]));
    return Object.fromEntries(entries);
  }
  return node;
}

const files = fs.readdirSync(sourceDir).filter((name) => name.endsWith('.json')).sort((a, b) => {
  const order = (name) => name === 'intro.json' ? 0 : name === 'conclusion.json' ? 99 : Number.parseInt(name, 10);
  return order(a) - order(b);
});
if (files.length !== 23) throw new Error(`Expected 23 source sections, found ${files.length}`);

const chapters = await Promise.all(files.map(async (name, index) => {
  const source = JSON.parse(fs.readFileSync(path.join(sourceDir, name), 'utf8'));
  const translated = await translateNode(source);
  console.log(`${index + 1}/${files.length} ${name}`);
  return translated;
}));
fs.writeFileSync(cacheFile, JSON.stringify(cache, null, 2), 'utf8');

const bundle = {
  schemaVersion: 1,
  id: `encyclopedia_character_${targetLanguage}_draft`,
  sourceLanguage: 'tg',
  language: targetLanguage,
  title: targetLanguage === 'ru' ? 'Энциклопедия исламского характера' : targetLanguage === 'uz' ? 'Islomiy axloq ensiklopediyasi' : 'Encyclopedia of Islamic Character',
  editorialStatus: 'translation_draft',
  religiousReviewStatus: 'pending',
  translationReviewStatus: 'pending',
  publicationStatus: 'not_connected',
  sourcePath: 'assets/book/chapters',
  chapterCount: chapters.length,
  chapters,
};
fs.writeFileSync(outputFile, JSON.stringify(bundle, null, 2) + '\n', 'utf8');
console.log(outputFile);
