import fs from 'node:fs';
import path from 'node:path';

const root=process.cwd();
const report=JSON.parse(fs.readFileSync(path.join(root,'docs','development_topics_35000_validation.json'),'utf8'));
const areas={
  heart:{title:'Сердце',expected:32,folder:'heart_32_editorial_review'},
  character:{title:'Характер',expected:41,folder:'character_41_editorial_review'},
  family:{title:'Семья',expected:38,folder:'family_38_editorial_review'},
  life_responsibility:{title:'Жизнь и ответственность',expected:61,folder:'life_responsibility_61_editorial_review'},
};
const inbox=path.join(root,'content_inbox','topics');
for(const [area,config] of Object.entries(areas)){
  const rows=report.files.filter((x)=>x.language==='ru'&&x.area===area&&x.characters<35000).sort((a,b)=>a.title.localeCompare(b.title,'ru'));
  if(rows.length!==config.expected) throw new Error(`${area}: expected ${config.expected}, found ${rows.length}`);
  const dir=path.join(inbox,config.folder);
  fs.mkdirSync(dir,{recursive:true});
  const registry={area,title:config.title,expected:config.expected,publicationStatus:'not_connected',religiousReviewStatus:'pending',translationReviewStatus:'pending',topics:rows.map((x,i)=>({number:i+1,lessonId:x.lessonId,title:x.title,sourceFilename:x.filename,currentRussianCharacters:x.characters}))};
  fs.writeFileSync(path.join(dir,'REGISTRY.json'),JSON.stringify(registry,null,2)+'\n','utf8');
  const md=[`# ${config.title}: редакционный реестр`,'',`Тем: ${rows.length}`,'','| № | Название | Текущий RU-объём |','|---:|---|---:|',...rows.map((x,i)=>`| ${i+1} | ${x.title.replaceAll('|','\\|')} | ${x.characters} |`),'','Статусы: religious review — pending; native language review — pending; publication — not connected.',''];
  fs.writeFileSync(path.join(dir,'REGISTRY.md'),md.join('\n'),'utf8');
  console.log(JSON.stringify({area,folder:dir,count:rows.length}));
}
