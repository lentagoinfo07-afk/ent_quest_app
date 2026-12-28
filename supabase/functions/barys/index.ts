import { generate } from "../barys-ai/gemini.ts";
import {sourceFor} from './sources.js';
import {validRequest,tutor} from './policy.js';

const headers={'Access-Control-Allow-Origin':'*','Access-Control-Allow-Headers':'authorization, apikey, x-client-info, content-type','Access-Control-Allow-Methods':'POST, OPTIONS'};
const reply=(status:number,answer:string|null=null)=>Response.json({answer},{status,headers});
const env=(key:string)=>Deno.env.get(key)??'';

async function model(instructions:string,data:unknown) {
  return generate({model:env('BARYS_MODEL')||'gemini-3.1-flash-lite',
    instructions,input:JSON.stringify(data),max_output_tokens:650},
    env('GEMINI_API_KEY').trim(),AbortSignal.timeout(7500));
}

Deno.serve(async req=>{
  if(req.method==='OPTIONS')return new Response(null,{headers});
  if(req.method!=='POST')return reply(405);
  const token=req.headers.get('Authorization');
  if(!token?.startsWith('Bearer '))return reply(401);
  try{
    const url=env('SUPABASE_URL');
    const auth=await fetch(url+'/auth/v1/user',{headers:{apikey:env('SUPABASE_ANON_KEY'),Authorization:token}});
    if(!auth.ok)return reply(401);
    const user=await auth.json();
    if(!user.id||user.is_anonymous)return reply(403);
    const {topic,lang,question}=await req.json();
    const source=sourceFor(topic,lang);
    if(!source||!validRequest(question))return reply(400);
    if(!env('GEMINI_API_KEY').trim())return reply(503);
    const key=env('SUPABASE_SERVICE_ROLE_KEY');
    const quota=await fetch(url+'/rest/v1/rpc/barys_reserve',{
      method:'POST',headers:{apikey:key,Authorization:'Bearer '+key,'Content-Type':'application/json'},
      body:JSON.stringify({account:user.id})
    });
    if(!quota.ok)return reply(503);
    if((await quota.json())!==true)return reply(429);
    const answer=await tutor(source,question,lang,model);
    return reply(200,answer??(lang==='kk'?'Осы тақырып бойынша жауап беруге материал жеткіліксіз.':'Не могу подтвердить ответ по материалам этой темы.'));
  }catch{return reply(502);}
});
