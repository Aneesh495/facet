import { chromium } from "playwright";
import assert from "node:assert/strict";import { readFile } from "node:fs/promises";import { createHash } from "node:crypto";
const [url,dir]=process.argv.slice(2), native=JSON.parse(await readFile(dir+"/proofs.json","utf8"));
const digest=bytes=>createHash("sha256").update(bytes).digest("hex");
assert.equal(digest(await readFile(dir+"/facet-symbolic-proofs.tar.gz")),native.archive_sha256);
const browser=await chromium.launch({headless:true});
try {for(const viewport of [{width:1280,height:800},{width:390,height:844}]){
const page=await browser.newPage({viewport});const errors=[];page.on("pageerror",e=>errors.push(e.message));await page.goto(url);await page.locator("#status").filter({hasText:"42 source digests verified"}).waitFor();
for(const r of native.records){await page.getByRole("button",{name:r.name,exact:true}).click();for(const [i,label] of ["Theorem","Positive fixture","Rejected control"].entries()){await page.getByRole("button",{name:label,exact:true}).click();assert.equal(await page.locator("#source").textContent(),r.files[i].source);assert.equal(await page.locator("#digest").textContent(),"SHA-256 "+r.files[i].sha256)}}
await page.locator("#filter").fill("permutation");assert.equal(await page.locator("#count").textContent(),"3 of 14 modules");await page.locator("#filter").fill("no-such-proof");assert.equal(await page.locator("#title").textContent(),"No matching proof");assert.equal(await page.locator("#source").textContent(),"");await page.getByRole("button",{name:"Reset"}).click();assert.equal(await page.locator("#title").textContent(),"Boundary");assert.equal(await page.locator("#source").textContent(),native.records[0].files[0].source);
const layout=await page.evaluate(()=>({width:window.innerWidth,actual:document.documentElement.scrollWidth,source:document.querySelector("pre").clientWidth}));assert.ok(layout.actual<=layout.width,JSON.stringify(layout));assert.ok(layout.source>0);const req=await page.request.get(new URL("facet-symbolic-proofs.tar.gz",url).href);assert.equal(req.ok(),true);assert.equal(digest(await req.body()),native.archive_sha256);assert.deepEqual(errors,[]);await page.close();
}console.log("42 exact native source tabs per viewport; search, empty, reset, overflow and archive SHA-256 verified.")}
finally{await browser.close()}
