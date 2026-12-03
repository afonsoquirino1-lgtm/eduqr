/* Shared transfer logic: pure functions, no database writes. */
const ExamTransfer=(()=>{
const clone=x=>JSON.parse(JSON.stringify(x));
function validate(p){
 if(p?.format!=='eduqr-omr-transfer'||p.version!==1||typeof p.examId!=='string'||!p.examId||!Number.isInteger(p.year)||p.year<2000||p.year>2100||typeof p.turma!=='string'||!p.turma||typeof p.subject!=='string'||!p.subject||p.subject.length>100||!['1','2','3','4','annual'].includes(p.period)||!['1','2','3','r1','r2','r3','f'].includes(p.slot)||((p.slot==='f')!==(p.period==='annual'))||!Array.isArray(p.results)||!p.results.length||p.results.length>1000)throw Error('Arquivo de correção inválido.');
 const seen=new Set();for(const x of p.results){if(typeof x.student_id!=='string'||!x.student_id||x.student_id.length>100||seen.has(x.student_id)||!GradeRules.valid(x.grade))throw Error('Identificador, duplicidade ou nota inválida.');seen.add(x.student_id)}return p
}
function plan(p,c,rows){validate(p);if(p.year!==c.year||p.turma!==c.turma||p.subject!==c.subject||p.period!==c.period)throw Error('O arquivo não corresponde aos filtros selecionados.');
 const by=new Map(rows.map(r=>[r.s.id,r])),out=[];
 for(const x of p.results){const row=by.get(x.student_id);if(!row){out.push({id:x.student_id,status:'Estudante não encontrado'});continue}
 const d=clone(row.draft),name=row.s.nome;let previous,reason;
 if(p.slot==='f'){const m=GradeRules.annual(d);previous=d.final;if(m===null||m>=6)reason='Prova final não habilitada';else d.final=x.grade}
 else{const rec=p.slot.startsWith('r'),i=Number(p.slot.replace('r',''))-1;if(![2,3].includes(c.count)||i>=c.count){out.push({name,id:x.student_id,status:'Coluna incompatível com a carga horária'});continue}
 const b=d[c.period]||{count:c.count,ex:Array.from({length:c.count},()=>({n:null,r:null}))};if(b.count!==c.count||!Array.isArray(b.ex)||b.ex.length!==c.count){out.push({name,id:x.student_id,status:'Carga horária incompatível'});continue}
 const e=b.ex[i];previous=e[rec?'r':'n'];if(rec&&(!GradeRules.valid(e.n)||e.n>=6))reason='Recuperação não habilitada';else if(!rec&&e.r!=null&&x.grade>=6)reason='Alteração invalidaria recuperação existente';else{e[rec?'r':'n']=x.grade;d[c.period]=b}}
 const status=reason|| (previous!=null?(previous===x.grade?'Nota já igual':'Nota existente preservada'):'Pronto para lançar');
 out.push({id:x.student_id,name,grade:x.grade,previous,status,draft:status==='Pronto para lançar'?d:null})
 }return out
}
return {validate,plan};
})();