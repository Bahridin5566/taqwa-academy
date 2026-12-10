import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const lessonId = process.argv[2];
const targets = process.argv.slice(3);
if (!lessonId || !targets.length || targets.some((lang) => !['tg', 'uz', 'en'].includes(lang))) {
  throw new Error('Usage: node tools/translate_development_topic_from_ru.mjs <lessonId> <tg|uz|en> [...]');
}

const ruDir = path.join(root, 'assets', 'content', 'ru', 'development_topics');
const ruIndex = JSON.parse(fs.readFileSync(path.join(ruDir, 'index.json'), 'utf8'));
const ruCatalog = ruIndex.topics.find((topic) => topic.id === lessonId);
if (!ruCatalog) throw new Error(`Unknown lessonId: ${lessonId}`);
const ruFilename = fs.readdirSync(ruDir).find((name) => {
  if (!name.endsWith('.json') || name === 'index.json') return false;
  return JSON.parse(fs.readFileSync(path.join(ruDir, name), 'utf8')).lessonId === lessonId;
});
if (!ruFilename) throw new Error(`Russian file not found for ${lessonId}`);
const source = JSON.parse(fs.readFileSync(path.join(ruDir, ruFilename), 'utf8'));

const delay = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function translateLanguage(targetLanguage) {
  const targetDir = path.join(root, 'assets', 'content', targetLanguage, 'development_topics');
  const targetIndex = JSON.parse(fs.readFileSync(path.join(targetDir, 'index.json'), 'utf8'));
  const targetCatalog = targetIndex.topics.find((topic) => topic.id === lessonId);
  if (!targetCatalog) throw new Error(`Missing ${targetLanguage} catalog row for ${lessonId}`);
  const targetFilename = fs.readdirSync(targetDir).find((name) => {
    if (!name.endsWith('.json') || name === 'index.json') return false;
    try { return JSON.parse(fs.readFileSync(path.join(targetDir, name), 'utf8')).lessonId === lessonId; } catch { return false; }
  }) ?? ruFilename;
  const cacheFile = path.join(root, 'content_inbox', 'topics', `.ru_${targetLanguage}_${lessonId}_translation_cache.json`);
  const cache = fs.existsSync(cacheFile) ? JSON.parse(fs.readFileSync(cacheFile, 'utf8')) : {};
  let active = 0;
  const waiters = [];
  const acquire = async () => { if (active >= 6) await new Promise((resolve) => waiters.push(resolve)); active += 1; };
  const release = () => { active -= 1; waiters.shift()?.(); };

  async function translateText(value) {
    if (!value || !/[А-Яа-яЁё]/u.test(value)) return value;
    if (cache[value]) return cache[value];
    const chunks = [];
    let rest = value;
    while (rest.length > 3300) {
      let cut = rest.lastIndexOf('\n', 3300);
      if (cut < 800) cut = rest.lastIndexOf('. ', 3300) + 1;
      if (cut < 800) cut = 3300;
      chunks.push(rest.slice(0, cut));
      rest = rest.slice(cut);
    }
    chunks.push(rest);
    const translated = [];
    for (const chunk of chunks) {
      let done = false;
      let lastError;
      for (let attempt = 1; attempt <= 5 && !done; attempt += 1) {
        await acquire();
        try {
          const url = new URL('https://translate.googleapis.com/translate_a/single');
          url.searchParams.set('client', 'gtx');
          url.searchParams.set('sl', 'ru');
          url.searchParams.set('tl', targetLanguage);
          url.searchParams.set('dt', 't');
          url.searchParams.set('q', chunk);
          const response = await fetch(url, { headers: { 'User-Agent': 'Taqwa-Academy-editorial-translation/1.0' } });
          if (!response.ok) throw new Error(`HTTP ${response.status}`);
          const data = await response.json();
          translated.push(data[0].map((part) => part[0]).join(''));
          done = true;
        } catch (error) {
          lastError = error;
        } finally {
          release();
        }
        if (!done) await delay(attempt * 1000);
      }
      if (!done) throw lastError;
    }
    cache[value] = translated.join('');
    return cache[value];
  }

  async function translateBlock(block) {
    const translated = { ...block };
    if (block.title) translated.title = await translateText(block.title);
    if (block.text) translated.text = await translateText(block.text);
    if (Array.isArray(block.items)) translated.items = await Promise.all(block.items.map(translateText));
    return translated;
  }

  const blocks = await Promise.all(source.blocks.map(translateBlock));
  const result = {
    ...source,
    title: targetCatalog.title,
    subtitle: await translateText(source.subtitle),
    metadata: {
      ...source.metadata,
      authoringStatus: 'machine_translated_draft',
      contentReviewStatus: 'pending',
      religiousReviewStatus: 'pending',
      translationStatus: 'pending_full_native_review',
      sourceVerificationStatus: 'pending',
      publicationStatus: 'not_connected',
      version: '2.0.0-draft',
      lastUpdated: '2026-08-22',
    },
    sources: source.sources.map((item) => ({ ...item, verificationStatus: 'pending' })),
    blocks,
  };
  fs.writeFileSync(path.join(targetDir, targetFilename), JSON.stringify(result, null, 2) + '\n', 'utf8');
  fs.writeFileSync(cacheFile, JSON.stringify(cache, null, 2), 'utf8');
  console.log(JSON.stringify({ targetLanguage, file: path.join(targetDir, targetFilename), characters: [...fs.readFileSync(path.join(targetDir, targetFilename), 'utf8')].length, blocks: blocks.length }));
}

for (const target of targets) await translateLanguage(target);
