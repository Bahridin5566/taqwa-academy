import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const languages = ['ru', 'tg', 'uz', 'en'];
const minCharacters = 35000;
const maxCharacters = 45000;
const allRows = [];

const normalize = (value) => String(value ?? '').replace(/\s+/gu, ' ').trim().toLowerCase();
const textOf = (block) => [block.title, block.text, ...(Array.isArray(block.items) ? block.items : [])].filter(Boolean).join('\n');

for (const language of languages) {
  const directory = path.join(root, 'assets', 'content', language, 'development_topics');
  const index = JSON.parse(fs.readFileSync(path.join(directory, 'index.json'), 'utf8'));
  const indexById = new Map(index.topics.map((topic) => [topic.id, topic]));
  for (const filename of fs.readdirSync(directory).filter((name) => name.endsWith('.json') && name !== 'index.json')) {
    const absolute = path.join(directory, filename);
    const raw = fs.readFileSync(absolute, 'utf8');
    const issues = [];
    let topic;
    try {
      topic = JSON.parse(raw);
    } catch (error) {
      allRows.push({ language, filename, lessonId: '', title: '', characters: [...raw].length, issues: [`invalid_json: ${error.message}`] });
      continue;
    }

    const lessonId = topic.lessonId;
    const catalog = indexById.get(lessonId);
    const blocks = Array.isArray(topic.blocks) ? topic.blocks : [];
    const characters = [...raw].length;
    const blockIds = blocks.map((block) => block.id).filter(Boolean);
    const blockTypes = new Set(blocks.map((block) => block.type));
    const sources = Array.isArray(topic.sources) ? topic.sources : [];

    if (!lessonId) issues.push('missing_lessonId');
    if (!catalog) issues.push('lessonId_not_in_index');
    if (catalog && catalog.title !== topic.title) issues.push('title_differs_from_index');
    if (characters < minCharacters) issues.push(`under_minimum:${characters}`);
    if (characters > maxCharacters) issues.push(`over_maximum:${characters}`);
    if (!topic.subtitle) issues.push('missing_subtitle');
    if (!topic.metadata || typeof topic.metadata !== 'object') issues.push('missing_metadata');
    if (topic.metadata?.religiousReviewStatus !== 'pending' && topic.metadata?.religiousReviewStatus !== 'reviewed') issues.push('invalid_religiousReviewStatus');
    if (topic.metadata?.sourceVerificationStatus !== 'pending' && topic.metadata?.sourceVerificationStatus !== 'reviewed') issues.push('invalid_sourceVerificationStatus');
    if (sources.length < 3) issues.push(`insufficient_source_groups:${sources.length}`);
    if (!sources.some((source) => source.type === 'quran')) issues.push('missing_quran_source');
    if (!sources.some((source) => source.type === 'hadith')) issues.push('missing_hadith_source');
    if (!blocks.length) issues.push('missing_blocks');
    if (blockIds.length !== new Set(blockIds).size) issues.push('duplicate_block_ids');

    const requiredTypes = ['introduction', 'quranEvidence', 'hadithEvidence', 'commonMistake', 'questions', 'practice', 'summary'];
    for (const type of requiredTypes) if (!blockTypes.has(type)) issues.push(`missing_block_type:${type}`);
    if (blocks.filter((block) => block.type === 'quranEvidence').length < 2) issues.push('fewer_than_2_quran_blocks');
    if (blocks.filter((block) => block.type === 'hadithEvidence').length < 2) issues.push('fewer_than_2_hadith_blocks');
    if (blocks.filter((block) => block.type === 'commonMistake').length < 6) issues.push('fewer_than_6_common_mistakes');

    const longParagraphs = blocks
      .flatMap((block) => [block.text, ...(Array.isArray(block.items) ? block.items : [])])
      .filter((value) => typeof value === 'string' && normalize(value).length >= 160);
    const duplicateParagraphGroups = [...new Set(longParagraphs.map(normalize))]
      .filter((paragraph) => longParagraphs.map(normalize).filter((candidate) => candidate === paragraph).length > 1).length;
    if (duplicateParagraphGroups) issues.push(`duplicate_long_paragraph_groups:${duplicateParagraphGroups}`);

    const unresolved = blocks.map(textOf).join('\n').match(/\[[А-ЯA-ZЁӢӮҚҒҲҶ][^\]]{2,}\]/gu)?.length ?? 0;
    if (unresolved) issues.push(`unresolved_placeholders:${unresolved}`);

    allRows.push({ language, filename, lessonId, title: topic.title, area: catalog?.area ?? '', characters, blockCount: blocks.length, sourceCount: sources.length, issues });
  }
}

const failing = allRows.filter((row) => row.issues.length);
const under = allRows.filter((row) => row.characters < minCharacters);
const report = {
  generatedAt: new Date().toISOString(),
  scope: 'assets/content/{ru,tg,uz,en}/development_topics/*.json excluding index.json and manifests',
  thresholds: { minCharacters, maxCharacters },
  totals: {
    files: allRows.length,
    passing: allRows.length - failing.length,
    failing: failing.length,
    underMinimum: under.length,
    byLanguage: Object.fromEntries(languages.map((language) => [language, {
      files: allRows.filter((row) => row.language === language).length,
      passing: allRows.filter((row) => row.language === language && !row.issues.length).length,
      underMinimum: under.filter((row) => row.language === language).length,
    }])),
  },
  files: allRows,
};

const reportFile = path.join(root, 'docs', 'development_topics_35000_validation.json');
fs.writeFileSync(reportFile, JSON.stringify(report, null, 2) + '\n', 'utf8');
console.log(JSON.stringify({ reportFile, ...report.totals }));
if (process.argv.includes('--strict') && failing.length) process.exitCode = 1;
