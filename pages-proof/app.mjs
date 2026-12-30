const $=id=>document.getElementById(id); let data, selected, mode=0;
const hash=async text=>Array.from(new Uint8Array(await crypto.subtle.digest("SHA-256",new TextEncoder().encode(text))),b=>b.toString(16).padStart(2,"0")).join("");
function render(){
 if(!data)return;
 const matches=data.records.filter(x=>x.name.toLowerCase().includes($("filter").value.trim().toLowerCase()));
 $("count").textContent=matches.length+" of "+data.records.length+" modules";
 if(!matches.includes(selected))selected=matches[0];
 $("proof-list").replaceChildren();
 for(const entry of matches){const button=document.createElement("button");button.textContent=entry.name;button.setAttribute("aria-pressed",String(entry===selected));button.addEventListener("click",()=>{selected=entry;mode=0;render()});$("proof-list").append(button)}
 for(const btn of $("tabs").querySelectorAll("button")){btn.disabled=!selected;btn.setAttribute("aria-pressed",String(Number(btn.dataset.mode)===mode))}
 $("title").textContent=selected?.name??"No matching proof";
 const f=selected?.files[mode];
 $("scope").textContent=f?["Native theorem source (compiler checked)","Positive fixture (accepted by native build)","Intentionally false fixture (rejected by native build)"][mode]:"Try another term or reset the filter.";
 $("path").textContent=f?.path??"";$("digest").textContent=f?"SHA-256 "+f.sha256:"";$("source").textContent=f?.source??"";
}
$("filter").addEventListener("input",()=>{mode=0;render()});
$("reset").addEventListener("click",()=>{$("filter").value="";selected=data?.records[0];mode=0;render()});
for(const btn of $("tabs").querySelectorAll("button"))btn.addEventListener("click",()=>{mode=Number(btn.dataset.mode);render()});
try {
 const response=await fetch("./proofs.json");if(!response.ok)throw new Error("Proof data unavailable");
 data=await response.json();
 if(data.records.length!==14||new Set(data.records.map(r=>r.name)).size!==14)throw new Error("Unexpected manifest");
 for(const r of data.records){ if(r.files.length!==3)throw new Error("Incomplete fixture set");for(const f of r.files){if(await hash(f.source)!==f.sha256)throw new Error("Source integrity check failed")}}
 $("status").textContent="42 source digests verified · Agda 2.6.3 build evidence";
 $("archive").textContent="Archive SHA-256 "+data.archive_sha256;
 render();
}catch(e){data=null;$("status").textContent="Cannot verify proof evidence: "+e.message;$("download").hidden=true;$("tabs").hidden=true;$("reset").disabled=true;$("filter").disabled=true}
