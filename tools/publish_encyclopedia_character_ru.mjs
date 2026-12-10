/**
 * Publish Russian Islamic Character encyclopedia from inbox draft
 * into assets/content/ru/encyclopedia_character/.
 *
 * Usage: node tools/publish_encyclopedia_character_ru.mjs
 */
import fs from 'node:fs';
import path from 'node:path';

const ROOT = process.cwd();
const DRAFT = path.join(
  ROOT,
  'content_inbox',
  'books',
  'encyclopedia_islamic_character_ru_draft.json',
);
const OUT_DIR = path.join(
  ROOT,
  'assets',
  'content',
  'ru',
  'encyclopedia_character',
);
const LESSONS_DIR = path.join(OUT_DIR, 'lessons');

function lessonType(id) {
  if (id === 'intro') return 'introduction';
  if (id === 'conclusion') return 'conclusion';
  return 'lesson';
}

const draft = JSON.parse(fs.readFileSync(DRAFT, 'utf8'));
if (!Array.isArray(draft.chapters) || draft.chapters.length !== 23) {
  throw new Error(
    `Expected 23 chapters, got ${draft.chapters?.length ?? 0}`,
  );
}

fs.mkdirSync(LESSONS_DIR, { recursive: true });

const indexLessons = [];
let totalBlocks = 0;

for (const [i, chapter] of draft.chapters.entries()) {
  const id = chapter.id;
  if (!id) throw new Error(`Chapter at index ${i} missing id`);

  const body = {
    id,
    number: chapter.number ?? i,
    partId: chapter.partId ?? 0,
    title: chapter.title ?? '',
    arabicTitle: chapter.arabicTitle ?? '',
    blocks: chapter.blocks ?? [],
  };

  totalBlocks += body.blocks.length;
  fs.writeFileSync(
    path.join(LESSONS_DIR, `${id}.json`),
    JSON.stringify(body, null, 2) + '\n',
    'utf8',
  );

  indexLessons.push({
    id,
    order: i,
    groupId: String(chapter.partId ?? 0),
    type: lessonType(id),
    title: chapter.title ?? '',
    subtitle: chapter.arabicTitle ?? '',
  });

  console.log(`wrote lessons/${id}.json (${body.blocks.length} blocks)`);
}

fs.writeFileSync(
  path.join(OUT_DIR, 'lessons.json'),
  JSON.stringify({ lessons: indexLessons }, null, 2) + '\n',
  'utf8',
);
console.log(`wrote lessons.json (${indexLessons.length} entries)`);

const manifestPath = path.join(OUT_DIR, 'manifest.json');
const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
manifest.id = 'encyclopedia_character';
manifest.language = 'ru';
manifest.title = draft.title || manifest.title;
manifest.status = 'available';
// Keep TG fallback for safety if a lesson file is missing; RU lessons take priority.
manifest.content = {
  indexFile: 'lessons.json',
  itemsDirectory: 'lessons',
  fallbackItemsDirectory: 'assets/book/chapters',
};
fs.writeFileSync(manifestPath, JSON.stringify(manifest, null, 2) + '\n', 'utf8');
console.log('updated manifest.json');

// Mark inbox draft as connected (local note only).
draft.publicationStatus = 'connected_ru_assets';
draft.connectedAt = '2026-08-21';
draft.connectedPath = 'assets/content/ru/encyclopedia_character';
fs.writeFileSync(DRAFT, JSON.stringify(draft, null, 2) + '\n', 'utf8');
console.log('updated draft publicationStatus');

console.log(
  `done: ${indexLessons.length} chapters, ${totalBlocks} blocks → ${LESSONS_DIR}`,
);
