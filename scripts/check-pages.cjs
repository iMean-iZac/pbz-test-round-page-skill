#!/usr/bin/env node
// Syntax-checks the inline <script> of every page (template and examples) with Node, and checks
// that each page still has the round data block and the controls the skill relies on.
// Usage: node scripts/check-pages.cjs   (from the repository root)
'use strict';

const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const DIR = 'skills/pbz-test-round-page';
const pages = [path.join(DIR, 'assets', 'template.html'),
    ...fs.readdirSync(path.join(DIR, 'examples')).filter(f => f.endsWith('.html')).map(f => path.join(DIR, 'examples', f))];
const NEEDED = ['const ROUND', 'const CASES', 'const SHEET', 'const STAGE', 'const TITLE', 'id="send"', 'id="copy"', 'id="copylog"', 'id="rnote"', 'id="wlog"'];

let failed = 0;
for (const page of pages) {
    const html = fs.readFileSync(page, 'utf8');
    const problems = [];
    if (!html.startsWith('<!DOCTYPE html>')) problems.push('does not start with <!DOCTYPE html>');
    for (const n of NEEDED) if (!html.includes(n)) problems.push(`missing ${n}`);
    const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]);
    if (!scripts.length) problems.push('no inline <script>');
    scripts.forEach((code, i) => {
        try { new vm.Script(code, { filename: `${page} script ${i + 1}` }); }
        catch (e) { problems.push(`script ${i + 1}: ${e.message}`); }
    });
    if (problems.length) { failed++; for (const p of problems) console.log(`::error file=${page}::${p}`); }
    else console.log(`ok ${page} (${scripts.length} script${scripts.length > 1 ? 's' : ''})`);
}
process.exit(failed ? 1 : 0);
