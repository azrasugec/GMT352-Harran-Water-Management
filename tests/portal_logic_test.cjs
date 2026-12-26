// Lightweight DOM harness: verifies UI logic, not browser rendering.
const fs=require('fs'),vm=require('vm'),assert=require('assert'),path=require('path');
class E{constructor(){this.children=[];this.style={};this.dataset={};this.classList={toggle(){}};this.value='';this.clientWidth=840;this.clientHeight=447;this._html=''}setAttribute(k,v){this[k]=v}append(e){this.children=this.children.filter(x=>x!==e);this.children.push(e)}add(e){this.append(e);if(!this.value)this.value=e.value}addEventListener(){}querySelector(){return this.children[0]}querySelectorAll(){return this.children}set innerHTML(v){this._html=v;this.children=[]}get innerHTML(){return this._html}}
const ids={}; const doc={getElementById:id=>ids[id]??=new E(),createElementNS:()=>new E(),createElement:()=>new E()};
const ctx={window:{addEventListener(){}},document:doc,Option:class{constructor(text,value){this.value=value}},console,Map,Date,Math,Number,Set};vm.createContext(ctx);
doc.getElementById('threshold').value='5.5';doc.getElementById('radius').value='750';for(let i=1;i<=5;i++){let b=new E();b.dataset.q='q'+i;doc.getElementById('tabs').append(b)}
const base=path.join(__dirname,'..','portal');vm.runInContext(fs.readFileSync(path.join(base,'data.js'),'utf8'),ctx);vm.runInContext(fs.readFileSync(path.join(base,'app.js'),'utf8'),ctx);
assert.equal(ids.high.textContent,'63 / 190');assert.equal(ids.tbody.children.length,3);function tab(i){ids.tabs.children[i-1].onclick()}
tab(2);assert.equal(ids.tbody.children.length,4);tab(3);assert.equal(ids.tbody.children.length,63);tab(4);assert.equal(ids.tbody.children.length,7);tab(5);assert.equal(ids.tbody.children.length,200);
ids.date.onchange({target:{value:'2025-07-31'}});tab(3);assert.equal(ids.tbody.children.length,65);
ids.parcel.onchange({target:{value:'MAP-002'}});assert.equal(ids.parcelTitle.textContent,'MAP-002');ids.threshold.value='7';ids.threshold.oninput();assert.equal(ids.tbody.children.length,0);
console.log('PASS: map initialization, 5 query tabs, date/parcel selection, adjustable threshold; DOM logic only.');
