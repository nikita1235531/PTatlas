export const adminPage = `<!doctype html>
<html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Universe · Ключи</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#0d1020;color:#e3e7ff;font:16px system-ui}
main{width:min(94%,600px);margin:6vh auto}section{border:1px solid #343957;background:#181d33;padding:20px;margin-top:12px;border-radius:20px}
h1,h2{margin:0 0 16px}h2{font-size:18px}label,small{display:block;color:#bbc4e4}
input,button{padding:10px;margin:6px 0;border-radius:10px;color:inherit;font:inherit;border:1px solid #384469;background:#0d132a}
input:not([type=checkbox]){width:100%}button{background:#4945b4;cursor:pointer}button:last-child{background:#8c3055}
pre{white-space:pre-wrap;overflow-wrap:anywhere;line-height:1.6}
</style><main><h1>Universe · Ключи</h1>
<label>Токен администратора<input type="password" id="auth" autocomplete="off"></label>
<section><h2>Выпуск ключа</h2><label>Дни с первого входа, 0 для бессрочного<input type="number" id="days" value="1" min="0" max="36500"></label>
<label><input type="checkbox" id="lock" checked> Привязать к первому устройству</label>
<button data-op="issue">Создать</button><small>Сохраните ключ сразу. Повторный показ недоступен.</small></section>
<section><h2>Управление</h2><label>ID ключа<input id="ident" maxlength="12" autocomplete="off"></label>
<button data-op="history">История</button> <button data-op="reset">Сброс HWID</button> <button data-op="revoke">Отозвать</button></section>
<pre id="result" aria-live="polite"></pre></main>
<script>
const el=id=>document.getElementById(id);
let busy=false;
for(const btn of document.querySelectorAll("button")) btn.onclick=async()=>{
 if(busy)return;
 const op=btn.dataset.op;
 if(["reset","revoke"].includes(op)&&!confirm(btn.innerText+" · "+el("ident").value+"?"))return;
 const days=el("days").valueAsNumber;
 const body=op==="issue"?{days,locked:el("lock").checked}:{id:el("ident").value.trim()};
 busy=true;
 try{
 const res=await fetch("/v2/admin/"+op,{method:"POST",headers:{Authorization:"Bearer "+el("auth").value,"Content-Type":"application/json"},body:JSON.stringify(body)});
 const data=await res.json();
 if(data.key)el("ident").value=data.id;
 el("result").textContent=data.key||data.history?.map(h=>new Date(h.at*1000).toISOString()+"  "+h.event+"  "+(h.device||"")).join("\\n")||data.status;
 }catch{el("result").textContent="Ошибка соединения"}finally{busy=false}
};
</script></html>`;
