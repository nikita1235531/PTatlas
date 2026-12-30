const $=s=>document.querySelector(s), id=s=>document.getElementById(s);
const toggle=id("toggle"), select=$("select"), connection=id("connection");
const ctx=$("canvas").getContext("2d");
let socket, demo=false, current, last=0, pending, timeout, fields="";
function text(el,value){id(el).textContent=value}
function show(status,online=false){
  connection.textContent=status;
  connection.classList.toggle("online",online);
  toggle.disabled=!online||!!pending;
  select.disabled=toggle.disabled||!!current?.night;
}
function list(target,items,empty,format){
  const node=id(target); node.replaceChildren();
  if(!items.length){
    const row=document.createElement("div");row.className="empty";row.textContent=empty;node.append(row);
  }
  for(const item of items){
    const [title,sub,right]=format(item);
    const row=document.createElement("div"),name=document.createElement("div"),tag=document.createElement("b");
    row.className="item row";name.textContent=title;tag.textContent=right;
    if(sub){const line=document.createElement("span");line.textContent=sub;name.append(line)}
    row.append(name,tag);node.append(row);
  }
}
function draw(points){
  const radius=Math.max(200,...points.map(p=>Math.ceil(Math.hypot(p.x,p.z)/100)*100));
  text("scale",radius+" stud");
  ctx.clearRect(0,0,640,640);ctx.save();ctx.translate(320,320);
  const circle=(r,fill)=>{ctx.beginPath();ctx.arc(0,0,r,0,Math.PI*2);if(fill){ctx.fillStyle=fill;ctx.fill()}else ctx.stroke()};
  ctx.strokeStyle="#283e6c";ctx.lineWidth=1.5;
  circle(280,"#080d20");
  for(let i=0;i<8;i++){ctx.beginPath();ctx.moveTo(0,0);ctx.lineTo(0,280);ctx.stroke();ctx.rotate(Math.PI/4)}
  for(const r of [70,140,210,280]) circle(r);
  ctx.fillStyle="#99b5e1";ctx.font="18px monospace";ctx.textAlign="center";
  ctx.fillText("N",0,-293);ctx.fillText("S",0,306);ctx.fillText("W",-300,6);ctx.fillText("E",300,6);
  for(const p of [...points,{x:0,z:0,kind:"self"}]){
    ctx.save();ctx.translate(p.x*275/radius,p.z*275/radius);
    const color=p.kind==="boss"?"#ff85e9":p.kind==="self"||p.friend?"#c1a8ff":"#99e8ff";
    circle(22,color+"21");
    if(p.kind==="self"){
      ctx.fillStyle="#fff";ctx.rotate(Math.PI/4);ctx.fillRect(-10,-10,20,20);
    }else if(p.kind==="player")circle(8,color);
    else {ctx.rotate(Math.PI/4);ctx.fillStyle=color;ctx.fillRect(-8,-8,16,16)}
    ctx.restore();
  }
  ctx.restore();
}
function render(s){
  last=Date.now();current=s;
  id("login").hidden=true;id("dash").hidden=false;id("unlink").hidden=false;
  if(pending&&s[pending.key]===pending.value){pending=null;clearTimeout(timeout)}
  show(demo?"Демо":"В сети",true);
  text("honey",new Intl.NumberFormat("ru",{notation:"compact",maximumFractionDigits:2}).format(s.honey));
  text("field",s.field);text("bag",s.bag+"%");$("progress").value=s.bag;
  text("status",s.running?"Фарм активен":"Фарм остановлен");
  toggle.textContent=s.running?"Остановить фарм":"Начать фарм";
  toggle.classList.toggle("stop",s.running);
  if(fields!==JSON.stringify(s.fields)){
    fields=JSON.stringify(s.fields);select.replaceChildren(...s.fields.map(f=>new Option(f,f)));
  }
  select.value=s.selected;
  text("note",pending?"Ждём подтверждения игры…":s.night?"Ночной режим фиксирует поле":demo?"Пример данных. Команды остаются в браузере.":"");
  const points=Array.isArray(s.points)?s.points:[],party=Array.isArray(s.party)?s.party:[];
  draw(points);
  const bosses=points.filter(p=>p.kind==="boss");
  text("bossCount","◆ Боссы · "+bosses.length);text("players","● Игроки · "+(points.length-bosses.length));
  list("bosses",bosses,"В зоне видимости боссов нет",p=>[p.name,"",p.distance]);
  text("members",party.length+" / 6");
  list("party",party,"Создай группу в настройках игры",p=>[p.name,p.field,(p.running?"▶︎ ":"■ ")+p.bag+"%"]);
}
function command(key,value){
  if(demo)return render({...current,[key]:value,...(key==="selected"?{field:value}:{})});
  if(socket?.readyState!==1||pending||Date.now()-last>8000)return;
  pending={key,value};show("В сети",true);text("note","Ждём подтверждения игры…");
  socket.send(JSON.stringify(key==="selected"?{type:"field",field:value}:{type:"farm",running:value}));
  timeout=setTimeout(()=>{pending=null;if(socket?.readyState===1&&Date.now()-last<8000){show("В сети",true);text("note","Игра не подтвердила команду")}},6500);
}
toggle.onclick=()=>command("running",!current.running);
select.onchange=()=>command("selected",select.value);
function disconnect(){
  const old=socket;socket=null;old?.close();pending=null;demo=false;clearTimeout(timeout);
  id("login").hidden=false;id("dash").hidden=true;id("unlink").hidden=true;show("Нет связи");
}
id("unlink").onclick=disconnect;
function connect(link){
  const match=link.trim().split("#").pop().match(/^([a-f0-9]{32})\.([a-f0-9]{32})$/);
  if(!match)return text("error","Проверь личную ссылку");
  disconnect();text("error","");show("Подключение");last=Date.now();id("unlink").hidden=false;
  const ws=socket=new WebSocket((location.protocol==="https:"?"wss://":"ws://")+location.host+"/live/"+match[1]);
  ws.onopen=()=>ws.send(JSON.stringify({type:"phone",key:match[2]}));
  ws.onmessage=e=>{if(socket!==ws)return;const m=JSON.parse(e.data);if(m.type==="state"&&Array.isArray(m.fields))render(m)};
  ws.onclose=()=>{if(socket===ws){disconnect();text("error","Связь закрыта. Открой личную ссылку из игры ещё раз.")}};
}
setInterval(()=>{
  if(!socket)return;
  if(Date.now()-last>10000){socket.close();show("Нет связи");return}
  if(socket.readyState===1)socket.send('{"type":"ping"}');
},4000);
$("form").onsubmit=e=>{e.preventDefault();connect($("input").value);$("input").value=""};
id("demo").onclick=()=>{
  disconnect();demo=true;
  render({running:true,honey:63461521000,bag:72,selected:"Pine Tree Forest",field:"Pine Tree Forest",fields:["Pine Tree Forest","Rose Field","Coconut Field"],
    points:[{kind:"boss",name:"Windy Bee",distance:148,x:100,z:-109},{kind:"boss",name:"Coconut Crab",distance:297,x:-225,z:193},
    ...[[57,117],[-90,-65],[-174,34],[231,81]].map(([x,z])=>({x,z,kind:"player"}))],
    party:[{name:"Nova",field:"Pine Tree Forest",running:true,bag:72},{name:"Orbit",field:"Rose Field",running:false,bag:34}]});
};
function readLink(){
  if(!location.hash)return;
  const link=location.hash;
  history.replaceState(null,"","/");
  connect(link);
}
window.addEventListener("hashchange",readLink);
readLink();
