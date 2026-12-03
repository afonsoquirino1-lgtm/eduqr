/* Alpha 3: cadastro em lote e cartões sem credenciais. */
function parseRoster(text){
 const seen=new Set(), names=new Set(), rows=[];
 for(const [i,line] of text.split(/\r?\n/).entries()){
  if(!line.trim())continue;
  const parts=line.split(';').map(x=>x.trim());
  if(parts.length!==2||!parts[0]||!parts[1]||parts[0].length>100||parts[1].length>150)throw Error('Linha '+(i+1)+': use matrícula; nome.');
  const [registration,name]=parts;
  const norm=name.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase().replace(/\s+/g,' ').trim();
  if(seen.has(registration)||names.has(norm))throw Error('Linha '+(i+1)+': matrícula ou nome repetido. Confira possíveis homônimos e cadastre-os individualmente.');
  seen.add(registration);names.add(norm);rows.push({registration,name});
 }
 if(!rows.length||rows.length>100)throw Error('Informe de 1 a 100 estudantes.');
 return rows;
}
let rosterPreview=null;
function resetRoster(){rosterPreview=null;$('previewList').replaceChildren();$('importConfirm').hidden=true}
function resetSchoolTools(){resetRoster();$('qrList').replaceChildren();$('printCards').hidden=true;for(const id of ['importClass','qrClass'])$(id).replaceChildren(new Option('Selecione',''))}
function schoolOptions(open,all){option('importClass',open,'id',c=>c.name+' · '+c.year);option('qrClass',all,'id',c=>c.name+' · '+c.year)}
$('roster').oninput=resetRoster;$('importClass').onchange=resetRoster;
$('previewRoster').onclick=()=>run(async()=>{resetRoster();if(!profile||profile.role!=='admin'||profile.status!=='approved')throw Error('Acesso restrito.');const c=classes.find(c=>c.id===$('importClass').value);if(!c)throw Error('Selecione a turma.');const rows=parseRoster($('roster').value);rosterPreview={classId:c.id,rows};for(const s of rows)row('previewList',s.registration+' · '+s.name);$('importConfirm').hidden=false;say(rows.length+' estudante(s) na prévia. Confira antes de importar.')});
$('importConfirm').onclick=()=>run(async()=>{if(!rosterPreview||profile?.role!=='admin'||profile.status!=='approved')throw Error('Faça a prévia primeiro.');const p=rosterPreview;if(!confirm('Confirmar matrícula de '+p.rows.length+' estudante(s) nesta turma de testes?'))return;const n=await result(client.rpc('school_import_students',{p_class:p.classId,p_rows:p.rows}));$('roster').value='';await load();say(n+' matrícula(s) nova(s). Registros já existentes na turma foram preservados.')});
$('qrClass').onchange=()=>{$('qrList').replaceChildren();$('printCards').hidden=true};
$('generateCards').onclick=()=>run(async()=>{if(profile?.role!=='admin'||profile.status!=='approved')throw Error('Acesso restrito.');const c=classes.find(c=>c.id===$('qrClass').value);if(!c)throw Error('Selecione a turma.');if(typeof QRCode!=='function')throw Error('Biblioteca QR indisponível.');$('qrList').replaceChildren();$('printCards').hidden=true;const data=await result(client.from('school_enrollments').select('student_id,school_students(name,registration)').eq('class_id',c.id).eq('year',c.year));for(const e of data.sort((a,b)=>a.school_students.name.localeCompare(b.school_students.name,'pt-BR'))){const card=document.createElement('article');card.className='studentCard';for(const value of ['ECIT Gertrudes Leite · TESTE',e.school_students.name,c.name+' · '+c.year]){const t=document.createElement('p');t.textContent=value;card.append(t)}const qr=document.createElement('div');card.append(qr);new QRCode(qr,{text:'EDUQR8:'+e.student_id,width:144,height:144,correctLevel:QRCode.CorrectLevel.M});const note=document.createElement('small');note.textContent='Identificador universal · não é senha';card.append(note);$('qrList').append(card)}$('printCards').hidden=!data.length;say(data.length+' cartão(ões) gerado(s).')});
$('printCards').onclick=()=>{if($('qrList').children.length)window.print()};
