/* EduQR 7.0: cálculo pedagógico, sem arredondamento oficial presumido. */
const GradeRules=(()=>{
 const valid=v=>typeof v==='number'&&Number.isFinite(v)&&v>=0&&v<=10;
 const parse=v=>String(v).trim()===''?null:Number(String(v).trim().replace(',','.'));
 const avg=a=>a.length&&a.every(valid)?a.reduce((s,n)=>s+n,0)/a.length:null;
 const effective=e=>!valid(e?.n)?null:e.n<6&&valid(e.r)?Math.max(e.n,e.r):e.n;
 const bim=b=>b&&[2,3].includes(b.count)&&Array.isArray(b.ex)&&b.ex.length===b.count?avg(b.ex.map(effective)):null;
 const annual=d=>avg(['1','2','3','4'].map(k=>bim(d?.[k])));
 const outcome=d=>{const m=annual(d);if(m===null)return {m,final:null,need:null,status:'Bimestres incompletos'};if(m>=6)return {m,final:null,need:0,status:'Média 6 alcançada'};const need=Math.max(0,(5-.6*m)/.4);if(!valid(d.final))return {m,final:null,need,status:'Prova final pendente'};const final=.6*m+.4*d.final;return {m,final,need,status:final>=5?'Média após final alcançada':'Abaixo da média após final'}};
 const fmt=v=>v===null||v===undefined?'—':v.toLocaleString('pt-BR',{minimumFractionDigits:1,maximumFractionDigits:3});
 return {valid,parse,effective,bim,annual,outcome,fmt};
})();
