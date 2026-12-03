/* Alpha 5: isolated fixture classroom, shaped exactly like the individual grades screen. No network or storage. */
const ExamFixture=(()=>{
 const clone=x=>JSON.parse(JSON.stringify(x));
 const classes=[1,2,3].flatMap(n=>Array.from(n===1?'ABCDE':'ABCD',c=>n+'ª Série '+c)).concat('Prova Final');
 const ids=(turma,i)=>'fixture-'+classes.indexOf(turma)+'-'+(i+1);
 function students(turma){if(!classes.includes(turma))throw Error('Turma inválida.');return Array.from({length:5},(_,i)=>({id:ids(turma,i),nome:'Estudante fictício '+String.fromCharCode(65+i),turma}))}
 function rows(c){return students(c.turma).map((s,i)=>({s,draft:i===1&&c.period!=='annual'?{[c.period]:{count:c.count,ex:Array.from({length:c.count},(_,j)=>({n:j===0?0:null,r:null}))}}:{},dirty:false}))}
 function apply(p,c,rows){const plan=ExamTransfer.plan(p,c,rows);const copy=clone(rows);for(const x of plan){if(!x.draft)continue;const r=copy.find(r=>r.s.id===x.id);r.draft=clone(x.draft);r.dirty=true}return {plan,rows:copy}}
 return {classes,students,rows,apply};
})();