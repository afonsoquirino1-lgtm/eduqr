function validateBackup(d,turmas){
 const obj=x=>x!==null&&typeof x==='object'&&!Array.isArray(x), str=x=>typeof x==='string', id=x=>str(x)&&/^[a-zA-Z0-9-]{1,100}$/.test(x)&&!['constructor','prototype'].includes(x), date=x=>str(x)&&Number.isFinite(Date.parse(x));
 if(!obj(d)||!Array.isArray(d.students)||!Array.isArray(d.activities)||!obj(d.records))return false;
 if(!d.students.every(s=>obj(s)&&id(s.id)&&str(s.nome)&&s.nome.trim()&&str(s.matricula)&&turmas.includes(s.turma)))return false;
 if(!d.activities.every(a=>obj(a)&&id(a.id)&&str(a.titulo)&&a.titulo.trim()&&str(a.disciplina)&&turmas.includes(a.turma)&&['1','2','3','4'].includes(a.bimestre)&&date(a.data)))return false;
 const ss=new Map(d.students.map(s=>[s.id,s])),aa=new Map(d.activities.map(a=>[a.id,a]));if(ss.size!==d.students.length||aa.size!==d.activities.length)return false;
 return Object.entries(d.records).every(([k,r])=>{const parts=k.split('|');return parts.length===2&&aa.has(parts[0])&&ss.has(parts[1])&&aa.get(parts[0]).turma===ss.get(parts[1]).turma&&obj(r)&&date(r.date)&&(r.nota===''||((typeof r.nota==='string'||typeof r.nota==='number')&&String(r.nota).trim()!==''&&Number.isFinite(Number(r.nota))&&Number(r.nota)>=0&&Number(r.nota)<=10))});
}