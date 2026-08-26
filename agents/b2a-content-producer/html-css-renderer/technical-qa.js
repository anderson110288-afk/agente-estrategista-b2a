const fs=require('fs'),path=require('path');
const {chromium}=require('playwright');
function arg(n){const i=process.argv.indexOf(n);return i>=0?process.argv[i+1]:null}
async function main(){
  const manifestPath=path.resolve(arg('--manifest'));const reportPath=path.resolve(arg('--report'));
  const m=JSON.parse(fs.readFileSync(manifestPath,'utf8').replace(/^\uFEFF/,''));const checks=[];const issue=(code,detail)=>checks.push({code,status:'FAIL',detail});const pass=(code,detail)=>checks.push({code,status:'PASS',detail});
  if(Array.isArray(m.outputs)&&m.outputs.length===Number(m.expected_slides))pass('OUTPUT_COUNT',m.outputs.length);else issue('OUTPUT_COUNT',`${(m.outputs||[]).length}/${m.expected_slides}`);
  const browser=await chromium.launch({headless:true});
  try{for(const output of m.outputs||[]){if(!fs.existsSync(output)){issue('OUTPUT_EXISTS',output);continue}const page=await browser.newPage();await page.goto(`file:///${path.resolve(output).replace(/\\/g,'/')}`,{waitUntil:'load'});const size=await page.$eval('img',i=>({w:i.naturalWidth,h:i.naturalHeight,ok:i.complete&&i.naturalWidth>0}));await page.close();if(!size.ok)issue('FILE_OPENS',output);else pass('FILE_OPENS',output);if(size.w!==Number(m.dimensions.width)||size.h!==Number(m.dimensions.height))issue('DIMENSIONS',`${output}:${size.w}x${size.h}`);else pass('DIMENSIONS',`${size.w}x${size.h}`)}}finally{await browser.close()}
  const diagnostics=m.diagnostics||[];
  if(diagnostics.every(d=>(d.text_overflow||[]).length===0))pass('TEXT_OVERFLOW','zero');else issue('TEXT_OVERFLOW','detected');
  if(diagnostics.every(d=>!d.encoding_errors))pass('ENCODING','valid');else issue('ENCODING','replacement/mojibake detected');
  if(!m.logo.required||diagnostics.every(d=>d.logo_found))pass('LOGO','present/not required');else issue('LOGO','required logo missing');
  if(diagnostics.every(d=>(d.missing_assets||[]).length===0)&&!(m.assets||[]).some(a=>typeof a==='string'&&!/^https?:/.test(a)&&!fs.existsSync(a)))pass('ASSETS','present');else issue('ASSETS','missing');
  if(diagnostics.every(d=>(d.deformed_images||[]).length===0))pass('IMAGE_DEFORMATION','zero');else issue('IMAGE_DEFORMATION','detected');
  if(diagnostics.every(d=>(d.safe_zone_violations||[]).length===0))pass('SAFE_ZONES','valid');else issue('SAFE_ZONES','violation');
  if(m.color_space==='sRGB')pass('COLOR_SPACE','sRGB');else issue('COLOR_SPACE',m.color_space);
  const failures=checks.filter(c=>c.status==='FAIL');const report={job_id:m.job_id,status:failures.length?'FAIL':'PASS',production_manifest:manifestPath,checks,failures:failures.map(f=>f.code),checked_at:new Date().toISOString()};fs.writeFileSync(reportPath,JSON.stringify(report,null,2),'utf8');console.log(JSON.stringify(report));if(failures.length)process.exit(2);
}
main().catch(e=>{console.error(e.stack||e.message);process.exit(1)});
