const $=s=>document.querySelector(s);
let token="",timer;
async function call(action,id){
  const res=await fetch("/api/admin",{method:"POST",headers:{Authorization:"Bearer "+token,"Content-Type":"application/json"},body:JSON.stringify({action,id})});
  if(!res.ok)throw Error(res.status===401?"Проверь ключ администратора":res.status===403?"Доступ администратора не настроен":"Запрос не выполнен");
  return res.json();
}
function logout(){
  clearInterval(timer);token="";$("form").hidden=false;$("section").hidden=$("#exit").hidden=true;
  $("#rows").replaceChildren();$("#info").textContent="";
}
async function load(){
  const key=token;
  try{
    const rows=await call("list");
    if(!key||key!==token)return;
    const games=rows.filter(r=>r.kind==="live");
    $("#games").textContent=games.length;
    $("#phones").textContent=games.reduce((t,r)=>t+r.count,0);
    $("#groups").textContent=rows.length-games.length;
    $("form").hidden=true;$("section").hidden=$("#exit").hidden=false;
    $("#info").textContent="Обновлено в "+new Date().toLocaleTimeString()+" · Состояние может отставать до минуты";
    $("#rows").replaceChildren();
    for(const r of rows.sort((a,b)=>b.seen-a.seen)){
      const row=document.createElement("div"),name=document.createElement("div"),button=document.createElement("button");
      row.className="row item";
      const title=(r.kind==="live"?"Пульт ":"Группа ")+r.id.slice(0,8);
      name.textContent=title+" · "+r.count+(r.kind==="live"?" тел.":" уч.");
      button.textContent="Отключить";
      button.onclick=async()=>{
        if(!confirm("Закрыть подключение «"+title+"»?"))return;
        try{await call("close",r.id);await load()}catch(e){$("#info").textContent=e.message}
      };
      row.append(name,button);$("#rows").append(row);
    }
  }catch(e){logout();$("#info").textContent=e.message}
}
$("form").onsubmit=async e=>{
  e.preventDefault();token=$("input").value.trim();$("input").value="";
  await load();clearInterval(timer);if(token)timer=setInterval(load,20000);
};
$("#refresh").onclick=load;$("#exit").onclick=logout;
