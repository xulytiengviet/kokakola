// KK AI reference CLI (Node.js 22+, no npm dependencies).
import fs from "node:fs";
import path from "node:path";
import crypto from "node:crypto";
import {createRequire} from "node:module";
import {prepare,trainBigram,selfTest} from "./core.mjs";
const require=createRequire(import.meta.url);
const sha=x=>crypto.createHash("sha256").update(x).digest("hex");
const write=(p,x)=>fs.writeFileSync(p,JSON.stringify(x,null,2)+"\n",{flag:"wx"});
const read=p=>JSON.parse(fs.readFileSync(p,"utf8"));
const jsonl=p=>fs.readFileSync(p,"utf8").split(/\r?\n/u).filter(s=>s.trim()).map((s,i)=>{try{return JSON.parse(s)}catch{throw Error("invalid JSONL record "+(i+1))}});
const outJsonl=(p,rows)=>fs.writeFileSync(p,rows.map(x=>JSON.stringify(x)).join("\n")+(rows.length?"\n":""),{flag:"wx"});
try{
 const [cmd,input,output,conv,mode="cvss",vocab="8192",block="128"]=process.argv.slice(2);
 if(cmd==="test"){console.log(JSON.stringify(selfTest(),null,2));}
 else if(cmd==="prepare"){
  if(!input||!output||!conv)throw Error("prepare INPUT.jsonl NEW_DIR CONVERTER.js [cqn|cvss] [maxVocab] [block]");
  const converterPath=path.resolve(conv),converter=require(converterPath);
  const raw=fs.readFileSync(input),d=prepare(jsonl(input),converter,{mode,maxVocab:Number(vocab),block:Number(block)});
  fs.mkdirSync(output);
  write(path.join(output,"vocab.json"),d.vocab);
  for(const [name,rows] of Object.entries(d.splits))outJsonl(path.join(output,name+".jsonl"),rows);
  outJsonl(path.join(output,"provenance.jsonl"),d.provenance);
  const manifest={format:"kk-ai-v0.2",converter:converter.VERSION,converterSha256:sha(fs.readFileSync(converterPath)),inputSha256:sha(raw),config:d.config,stats:d.stats,vocabSize:d.vocab.length,special:{pad:0,unk:1,bos:2,eos:3}};
  write(path.join(output,"manifest.json"),manifest);console.log(JSON.stringify(manifest,null,2));
 }else if(cmd==="train-smoke"){
  if(!input||!output)throw Error("train-smoke DATA_DIR NEW_MODEL.json [epochs]");
  const m=read(path.join(input,"manifest.json"));if(m.format!=="kk-ai-v0.2")throw Error("unsupported data format");
  const vocab=read(path.join(input,"vocab.json")),splits={};for(const s of ["train","validation","test"])splits[s]=jsonl(path.join(input,s+".jsonl"));
  const r=trainBigram({vocab,splits},Number(conv??3));
  write(output,{...r,vocab,manifest:m});const {weights,...report}=r;console.log(JSON.stringify(report,null,2));
 }else{throw Error("Commands: test | prepare | train-smoke");}
}catch(e){console.error("KK AI: "+e.message);process.exitCode=1;}
