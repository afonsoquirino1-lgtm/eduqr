/* Backup 7.1: validação independente, sem gravações nem fotografias. */
const ExamBackup=(()=>{
const uuid=v=>typeof v==='string'&&/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(v);
const obj=v=>v!==null&&typeof v==='object'&&!Array.isArray(v);
function validate(raw,owner){
 if(!uuid(owner)||raw?.format!=='eduqr-exams-backup'||raw.version!==1||raw.owner!==owner||!Array.isArray(raw.exams)||raw.exams.length>10000)throw Error('Backup inválido ou de outra conta.');
 const seen=new Set();
 return raw.exams.map(row=>{
 const e=row?.config;if(!uuid(row?.id)||seen.has(row.id)||!obj(e)||e.id!==row.id||typeof e.title!=='string'||!e.title.trim()||e.title.length>100||typeof e.turma!=='string'||!e.turma.trim()||e.turma.length>100||typeof e.subject!=='string'||!e.subject.trim()||e.subject.length>100||!Number.isInteger(e.year)||e.year<2000||e.year>2100||!['1','2','3','4'].includes(e.period)||![2,3].includes(e.count)||!['1','2','3','r1','r2','r3','f'].includes(e.slot)||(e.slot!=='f'&&Number(e.slot.replace('r',''))>e.count))throw Error('Configuração de avaliação inválida.');
 seen.add(row.id);ExamOMR.layout(e.n);if(!Array.isArray(e.key)||e.key.length!==e.n||!e.key.every(k=>['A','B','C','D','E','*'].includes(k)))throw Error('Gabarito inválido.');
 ExamOMR.score(e.key,e.key.map(()=>''),e.total);
 if(!obj(row.results)||Object.keys(row.results).length>1000)throw Error('Resultados inválidos.');
 const results={};for(const [id,v] of Object.entries(row.results)){
 if(!/^[a-zA-Z0-9-]{1,100}$/.test(id)||id.startsWith('fixture-')||!Array.isArray(v?.details))throw Error('Identificador ou respostas inválidos.');
 const a=v.details.map(x=>x.answer);results[id]=ExamOMR.score(e.key,a,e.total);}
 return {id:row.id,config:{id:e.id,title:e.title,turma:e.turma,subject:e.subject,year:e.year,period:e.period,count:e.count,slot:e.slot,n:e.n,key:e.key.slice(),total:e.total},results};
 });
}
function plan(raw,owner,existing){const ids=new Set(existing);return validate(raw,owner).map(row=>({row,status:ids.has(row.id)?'preservada':'recuperável'}))}
return {validate,plan};
})();