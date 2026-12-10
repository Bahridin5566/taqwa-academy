/**
 * Parses content_inbox/topics/0_мой-путь into a Dart content catalog.
 * Also normalizes TG "Намози Фаҷр" / "Фаҷр" → "Намози Бомдод" / "Бомдод".
 */
import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const srcPath = path.join(root, 'content_inbox', 'topics', '0_мой-путь');
const outPath = path.join(
  root,
  'lib',
  'features',
  'ridha_path',
  'data',
  'ridha_path_stage_content.dart',
);

const stageOrder = [
  'begin_with_allah',
  'keep_obligatory',
  'live_dignified',
  'leave_good',
  'return_to_allah',
];

const langMap = { RU: 'ru', TG: 'tg', UZ: 'uz', EN: 'en' };

function fixTg(text) {
  return text
    .replaceAll('Намози Фаҷр', 'Намози Бомдод')
    .replaceAll('Намози Фаҷрро', 'Намози Бомдодро')
    .replaceAll('Фаҷрро', 'Бомдодро')
    .replaceAll('Фаҷр', 'Бомдод')
    .replaceAll('Азкори', 'Зикрҳои')
    .replaceAll('азкори', 'зикрҳои')
    .replaceAll('Азкор', 'Зикрҳо')
    .replaceAll('азкор', 'зикрҳо');
}

function dartString(s) {
  return `'${s
    .replace(/\\/g, '\\\\')
    .replace(/'/g, "\\'")
    .replace(/\r/g, '')
    .replace(/\n/g, '\\n')}'`;
}

function dartList(items) {
  if (!items.length) return 'const <String>[]';
  return `[\n${items.map((i) => `      ${dartString(i)},`).join('\n')}\n    ]`;
}

function parseBlocks(raw) {
  // Split by screen headers
  const screens = raw.split(/^# Экран \d+ — .+$/m).slice(1);
  if (screens.length !== 5) {
    throw new Error(`Expected 5 screens, got ${screens.length}`);
  }

  const result = {};

  screens.forEach((screenText, idx) => {
    const stageId = stageOrder[idx];
    result[stageId] = {};

    const langParts = screenText.split(/^## (RU|TG|UZ|EN)\s*$/m);
    // langParts: [preamble, LANG, body, LANG, body, ...]
    for (let i = 1; i < langParts.length; i += 2) {
      const langKey = langParts[i];
      let body = langParts[i + 1] || '';
      const lang = langMap[langKey];
      if (!lang) continue;

      // Drop optional "# emoji Title" line
      body = body.replace(/^# .+\n+/m, '');

      const sections = {};
      const sectionChunks = body.split(/^### .+$/m);
      const sectionTitles = [...body.matchAll(/^### (.+)$/gm)].map((m) => m[1].trim());

      sectionTitles.forEach((title, sIdx) => {
        sections[title] = (sectionChunks[sIdx + 1] || '').trim();
      });

      const mainKey = Object.keys(sections).find((k) =>
        /Главная мысль|Андешаи асосӣ|Asosiy fikr|Main message/i.test(k),
      );
      const rememberKey = Object.keys(sections).find((k) =>
        /Сегодня помни|Имрӯз дар хотир|Bugun esingda|Remember today/i.test(k),
      );
      const knowledgeKey = Object.keys(sections).find((k) =>
        /Укрепить знания|Донишатро|Bilimingni|Strengthen your knowledge/i.test(k),
      );
      const reflectionKey = Object.keys(sections).find((k) =>
        /Для размышления|Барои андеша|Tafakkur uchun|For reflection/i.test(k),
      );

      const mainRaw = sections[mainKey] || '';
      const mainMessageParagraphs = mainRaw
        .split(/\n\s*\n/)
        .map((p) => p.replace(/\n/g, ' ').trim())
        .filter(Boolean);

      const rememberToday = (sections[rememberKey] || '')
        .split('\n')
        .map((l) => l.replace(/^[✔✓]\s*/, '').trim())
        .filter(Boolean);

      const strengthenKnowledge = (sections[knowledgeKey] || '')
        .split('\n')
        .map((l) => l.replace(/^•\s*/, '').trim())
        .filter(Boolean);

      let reflection = (sections[reflectionKey] || '').trim();
      reflection = reflection
        .replace(/^>\s*/gm, '')
        .replace(/(?:^|\n)\s*---\s*(?=\n|$)/g, '\n')
        .replace(/\n+/g, ' ')
        .trim();

      let content = {
        mainMessageParagraphs,
        rememberToday,
        strengthenKnowledge,
        reflection,
      };

      if (lang === 'tg') {
        content = {
          mainMessageParagraphs: content.mainMessageParagraphs.map(fixTg),
          rememberToday: content.rememberToday.map(fixTg),
          strengthenKnowledge: content.strengthenKnowledge.map(fixTg),
          reflection: fixTg(content.reflection),
        };
      }

      result[stageId][lang] = content;
    }
  });

  return result;
}

const raw = fs.readFileSync(srcPath, 'utf8');
const data = parseBlocks(raw);

let dart = `// GENERATED from content_inbox/topics/0_мой-путь — do not edit by hand.
// Regenerate with: node _gen_ridha_path_content.mjs

import 'package:taqwa_academy/features/ridha_path/data/ridha_path_catalog.dart';

/// Localized body copy for one ridha-path stage screen.
class RidhaPathStageLocalizedContent {
  const RidhaPathStageLocalizedContent({
    required this.mainMessageParagraphs,
    required this.rememberToday,
    required this.strengthenKnowledge,
    required this.reflection,
  });

  final List<String> mainMessageParagraphs;
  final List<String> rememberToday;
  final List<String> strengthenKnowledge;
  final String reflection;
}

/// Stage detail texts keyed by stage id and language code (ru/tg/uz/en).
abstract final class RidhaPathStageContentCatalog {
  static RidhaPathStageLocalizedContent? forStage({
    required String stageId,
    required String languageCode,
  }) {
    final byLang = _content[stageId];
    if (byLang == null) return null;
    return byLang[languageCode] ?? byLang['ru'];
  }

  static const Map<String, Map<String, RidhaPathStageLocalizedContent>> _content = {
`;

for (const stageId of stageOrder) {
  dart += `    RidhaPathCatalog.${_constName(stageId)}: {\n`;
  for (const lang of ['ru', 'tg', 'uz', 'en']) {
    const c = data[stageId][lang];
    if (!c) throw new Error(`Missing ${stageId}/${lang}`);
    dart += `      '${lang}': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: ${dartList(c.mainMessageParagraphs)},
        rememberToday: ${dartList(c.rememberToday)},
        strengthenKnowledge: ${dartList(c.strengthenKnowledge)},
        reflection: ${dartString(c.reflection)},
      ),
`;
  }
  dart += `    },\n`;
}

dart += `  };
}
`;

function _constName(stageId) {
  const map = {
    begin_with_allah: 'beginWithAllah',
    keep_obligatory: 'keepObligatory',
    live_dignified: 'liveDignified',
    leave_good: 'leaveGood',
    return_to_allah: 'returnToAllah',
  };
  return map[stageId];
}

fs.writeFileSync(outPath, dart);
console.log('Wrote', outPath);
console.log('TG sample:', data.begin_with_allah.tg.rememberToday.find((x) => x.includes('Бомдод') || x.includes('Фаҷр')));
