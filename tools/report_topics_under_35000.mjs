import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const languages = ['ru', 'tg', 'uz', 'en'];
const rows = [];

for (const language of languages) {
  const directory = path.join(root, 'assets', 'content', language, 'development_topics');
  const index = JSON.parse(fs.readFileSync(path.join(directory, 'index.json'), 'utf8'));
  const titles = new Map(index.topics.map((topic) => [topic.id, topic.title]));
  for (const filename of fs.readdirSync(directory).filter((name) => name.endsWith('.json') && name !== 'index.json')) {
    const text = fs.readFileSync(path.join(directory, filename), 'utf8');
    const json = JSON.parse(text);
    const id = json.id || `topic_${path.basename(filename, '.json')}`;
    rows.push({
      language,
      title: titles.get(id) || '(название не найдено в index.json)',
      id,
      filename,
      characters: [...text].length,
    });
  }
}

const under = rows
  .filter((row) => row.characters < 35000)
  .sort((a, b) => languages.indexOf(a.language) - languages.indexOf(b.language) || a.characters - b.characters || a.title.localeCompare(b.title));

const escapeCell = (value) => String(value).replaceAll('|', '\\|').replaceAll('\n', ' ');
const counts = Object.fromEntries(languages.map((language) => [language, under.filter((row) => row.language === language).length]));
let markdown = `# Темы с объёмом менее 35 000 символов\n\n`;
markdown += `Проверена только область меню «Темы»: \`assets/content/{ru,tg,uz,en}/development_topics/*.json\`. `;
markdown += `Файлы \`index.json\`, манифесты, книги, курсы и \`content_inbox\` не учитывались. `;
markdown += `Подсчёт выполнен по Unicode-символам полного JSON-файла.\n\n`;
markdown += `- Проверено языковых файлов: ${rows.length}.\n`;
markdown += `- Менее 35 000 символов: ${under.length}.\n`;
markdown += `- RU: ${counts.ru}; TG: ${counts.tg}; UZ: ${counts.uz}; EN: ${counts.en}.\n\n`;

for (const language of languages) {
  const languageRows = under.filter((row) => row.language === language);
  markdown += `## ${language.toUpperCase()} — ${languageRows.length}\n\n`;
  markdown += `| № | Название | resourceId | Файл | Символов | Не хватает до 35 000 |\n`;
  markdown += `|---:|---|---|---|---:|---:|\n`;
  languageRows.forEach((row, index) => {
    markdown += `| ${index + 1} | ${escapeCell(row.title)} | ${escapeCell(row.id)} | ${escapeCell(row.filename)} | ${row.characters} | ${35000 - row.characters} |\n`;
  });
  markdown += '\n';
}

const report = path.join(root, 'docs', 'topics_under_35000_characters.md');
fs.writeFileSync(report, markdown, 'utf8');
console.log(JSON.stringify({ report, checked: rows.length, under: under.length, counts, minimum: Math.min(...under.map((row) => row.characters)), maximumUnder: Math.max(...under.map((row) => row.characters)) }));
