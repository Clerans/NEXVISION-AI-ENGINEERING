'use strict';
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '..');
const read = p => fs.readFileSync(path.join(root,p),'utf8').replace(/^\uFEFF/,'');
const json = p => JSON.parse(read(p));
const hash = p => crypto.createHash('sha256').update(fs.readFileSync(path.join(root,p))).digest('hex');
function walk(dir='') {
  const files=[];
  for (const item of fs.readdirSync(path.join(root,dir),{withFileTypes:true})) {
    const p = dir ? dir+'/'+item.name : item.name;
    if (p==='.git'||p==='dist'||p==='logs') continue;
    assert(!item.isSymbolicLink(),'Unexpected link '+p);
    if (item.isDirectory()) files.push(...walk(p));
    else { assert(item.isFile()); files.push(p); }
  }
  return files.sort();
}
function check() {
  const version=read('VERSION').trim();
  const pins=json('project-template/docs/standards/PINNED_DEPENDENCIES.json');
  assert.equal(pins.version,version);
  for (const doc of ['README.md','PROJECT-STATUS.md','START-HERE.md','RELEASE-NOTES.md']) {
    assert(read(doc).includes(version+'-rc1'),doc);
  }
  const files=walk();
  for(const f of files.filter(f=>f.endsWith('.json'))) json(f);
  const template=files.filter(f=>f.startsWith('project-template/'));
  assert.equal(template.length,63);
  assert.equal(template.filter(f=>f.endsWith('/SKILL.md')).length,12);
  const manifest=new Map();
  for (const line of read('SHA256SUMS.txt').trimEnd().split(/\r?\n/)) {
    const match=/^([a-f0-9]{64})  (.+)$/.exec(line);
    assert(match,'Malformed checksum entry');
    const [,digest,p]=match;
    assert(!manifest.has(p),'Duplicate '+p);
    manifest.set(p,digest);
  }
  const payload=files.filter(f=>f!=='SHA256SUMS.txt');
  assert.deepEqual([...manifest.keys()].sort(),payload,'Source inventory differs');
  for(const p of payload) assert.equal(hash(p),manifest.get(p),p);
  const proxy=require('./playwright-mcp-safe-proxy.js');
  assert.equal(proxy.parseArgs([]).pkg,'@playwright/mcp@'+pins.dependencies.playwrightMcp.pinnedVersion);
  assert(proxy.ALLOWED_TOOLS.has('browser_snapshot'));
  assert(!proxy.ALLOWED_TOOLS.has('browser_run_code_unsafe'));
  const env=proxy.buildSanitizedEnv({PATH:'test',SystemRoot:'C:\\Windows',TEST_ONLY_MARKER:'omit'});
  assert.equal(env.TEST_ONLY_MARKER,undefined);
  for (const file of ['package-release.ps1','.github/workflows/ci.yml']) {
    assert(read(file).includes('@upstash/context7-mcp@'+pins.dependencies.context7Mcp.pinnedVersion));
    assert(read(file).includes('-rc1.zip'));
  }
  return {version,sourceFiles:payload.length,sourceManifest:hash('SHA256SUMS.txt')};
}
function evidence() {
  const reports=['test-run-evidence','pwsh7-test-evidence'].map((name,i)=>{
    const r=json('logs/'+name+'.json'),s=r.Summary;
    assert(r.Environment.PowerShellVer.startsWith(i?'7.':'5.1.'));
    assert.equal(r.ReportVersion,read('VERSION').trim());
    assert.equal(r.ExitCode,0);
    assert.equal(r.IsReconciled,true);
    assert.equal(s.Failed,0); assert.equal(s.Skipped,0);
    assert(s.Discovered>0 && s.Discovered===s.Executed && s.Executed===s.Passed && s.Passed===r.Tests.length);
    assert(r.Tests.every(t=>t.Status==='PASS' && t.Id && t.Name));
    assert.equal(new Set(r.Tests.map(t=>t.Id)).size,r.Tests.length);
    return r.Tests.map(t=>[t.Id,t.Name]).sort();
  });
  assert.deepEqual(reports[0],reports[1],'Runtime test identities differ');
  const a=json('logs/psscriptanalyzer-results.json').Summary;
  assert.equal(a.Errors,0); assert(a.ScriptsAnalyzed===15);
  return {passedPerRuntime:reports[0].length,analyzerWarnings:a.Warnings};
}
function live() {
  const results=json('logs/mcp-verification-evidence.json');
  assert.deepEqual(results.map(r=>r.ServerName).sort(),['Context7','Playwright','Scrapling']);
  assert(results.every(r=>r.Status==='PASS'));
}
if(require.main===module) {
  const mode=process.argv[2];
  if(mode==='--live') live();
  else {
    assert(!mode||mode==='--evidence');
    const summary=check();
    if(mode) {
      Object.assign(summary,evidence());
      fs.writeFileSync(path.join(root,'logs','candidate-check.json'),JSON.stringify(summary,null,2));
    }
    console.log(summary);
  }
  console.log('PASS');
}
