import { readFile, writeFile, mkdir } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const directory = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(directory, '..');
const policy = JSON.parse(await readFile(path.join(directory, 'policy.json'), 'utf8'));
const ids = policy.sections.map(section => section.id);
if (new Set(ids).size !== ids.length || !policy.developerName ||
    !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(policy.supportEmail)) {
  throw new Error('Identitas atau bagian kebijakan tidak valid.');
}
const escape = text => text.replace(/[&<>"']/g, char => ({
  '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
}[char]));
const htmlText = text => escape(text).replaceAll(escape(policy.supportEmail),
  `<a href="mailto:${escape(policy.supportEmail)}">${escape(policy.supportEmail)}</a>`);
const sections = policy.sections.map(section => `
        <section id="${escape(section.id)}" aria-labelledby="${escape(section.id)}-title">
          <h2 id="${escape(section.id)}-title">${escape(section.title)}</h2>
${section.paragraphs.map(text => `          <p>${htmlText(text)}</p>`).join('\n')}
        </section>`).join('\n');
const contents = policy.sections.map(section =>
  `          <li><a href="#${escape(section.id)}">${escape(section.title)}</a></li>`).join('\n');
const html = `<!doctype html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="Kebijakan Privasi Q-Fuel. Informasi data lokal, lokasi, cadangan dan kontak Hadri Harazit.">
  <title>${escape(policy.title)}</title>
  <style>
    :root{color-scheme:light;--navy:#0b132b;--ink:#0f172a;--muted:#475569;--border:#dce3ec;--link:#006b80}
    *{box-sizing:border-box}html{scroll-padding-top:1.5rem}body{margin:0;background:#f4f7fa;color:var(--ink);font:1rem/1.75 system-ui,-apple-system,"Segoe UI",sans-serif;overflow-wrap:anywhere}
    a{color:var(--link);text-underline-offset:.2em}a:hover{text-decoration-thickness:2px}a:focus-visible{outline:3px solid #00b4d8;outline-offset:4px;border-radius:2px}
    .skip{position:absolute;left:1rem;top:-8rem;padding:.6rem 1rem;background:#fff;z-index:2}.skip:focus{top:1rem}
    header{background:var(--navy);color:#fff;border-bottom:4px solid #00b4d8}.header-inner{max-width:76rem;margin:auto;padding:1.25rem 2rem;display:flex;align-items:center;justify-content:space-between;gap:1rem}.brand{font-size:1.35rem;font-weight:750;letter-spacing:-.04em}.header-note{font-size:.95rem;color:#cbd5e1}
    main{max-width:76rem;margin:3rem auto;padding:0 2rem;display:grid;grid-template-columns:15rem minmax(0,1fr);gap:3rem;align-items:start}
    nav{position:sticky;top:2rem;font-size:.95rem}nav h2{font-size:1rem;margin:0 0 .75rem}nav ul{list-style:none;margin:0;padding:0;border-left:2px solid var(--border)}nav li a{display:block;padding:.4rem 0 .4rem 1rem;text-decoration:none;color:var(--muted)}nav li a:hover{color:var(--link);text-decoration:underline}
    article{min-width:0;padding:2.5rem 3rem;background:#fff;border:1px solid var(--border);border-radius:1rem}h1{font-size:clamp(2rem,4vw,2.9rem);line-height:1.15;letter-spacing:-.045em;margin:0 0 1rem}h2{font-size:1.35rem;line-height:1.35;letter-spacing:-.02em;margin:0 0 1rem}p{margin:.85rem 0}.date{color:var(--muted);margin-bottom:1.5rem}.contact{padding:1rem 1.25rem;border-left:4px solid #00b4d8;background:#f0f9fc;margin:1.5rem 0}.contact p{margin:.2rem 0}.app-id{font-size:.9rem;color:var(--muted)}section{margin-top:2rem;padding-top:2rem;border-top:1px solid var(--border)}footer{max-width:76rem;margin:0 auto;padding:0 2rem 2rem;color:var(--muted);font-size:.9rem}
    @media(max-width:850px){main{grid-template-columns:minmax(0,1fr);gap:1.5rem;margin:1.5rem auto}nav{position:static}nav ul{display:grid;grid-template-columns:repeat(2,minmax(0,1fr))}article{padding:2rem}}
    @media(max-width:480px){.header-inner{padding:1rem}main{padding:0 1rem}article{padding:1.5rem 1.1rem}.header-note{max-width:12rem;text-align:right}nav ul{grid-template-columns:1fr}footer{padding:0 1rem 1.5rem}}
    @media print{body{background:#fff;font-size:11pt}header,nav,footer,.skip{display:none}main{display:block;margin:0;padding:0}article{border:0;padding:0}a{color:inherit}section{break-inside:avoid}h1{font-size:26pt}}
  </style>
</head>
<body>
  <a class="skip" href="#isi">Lewati ke isi kebijakan</a>
  <header><div class="header-inner"><span class="brand">Q-Fuel</span><span class="header-note">SPBU dan catatan BBM pribadi</span></div></header>
  <main>
    <nav aria-label="Daftar isi kebijakan"><h2>Isi kebijakan</h2><ul>
${contents}
    </ul></nav>
    <article id="isi">
      <h1>${escape(policy.title)}</h1>
      <p class="date">Berlaku dan diperbarui <time datetime="${policy.effectiveDate}">${escape(policy.effectiveDateLabel)}</time></p>
      <p>${htmlText(policy.introduction)}</p>
      <div class="contact"><p><strong>Pengembang: ${escape(policy.developerName)}</strong></p><p>${htmlText(policy.supportEmail)}</p></div>
      <p class="app-id">Aplikasi Android: ${escape(policy.applicationId)}</p>
${sections}
    </article>
  </main>
  <footer>${escape(policy.appName)} · ${escape(policy.developerName)} · ${htmlText(policy.supportEmail)}</footer>
</body>
</html>
`;
const markdown = `# ${policy.title}\n\nBerlaku dan diperbarui: ${policy.effectiveDateLabel}.\n\nPengembang/pengelola: **${policy.developerName}**.\nEmail dukungan dan privasi: **${policy.supportEmail}**.\nAplikasi Android: \`${policy.applicationId}\`.\n\n${policy.introduction}\n\n` +
  policy.sections.map(section => `## ${section.title}\n\n${section.paragraphs.join('\n\n')}`).join('\n\n') + '\n';
const dartString = text => "'" + text.replaceAll('\\', '\\\\').replaceAll("'", "\\'")
  .replaceAll('$', '\\$').replaceAll('\n', '\\n').replaceAll('\r', '\\r') + "'";
function dartBody(paragraphs) {
  const words = paragraphs.join('\n\n').match(/\S+\s*/g) ?? [];
  const chunks = [];
  let chunk = '';
  for (const word of words) {
    if (chunk.length + word.length > 72 && chunk) { chunks.push(chunk); chunk = ''; }
    chunk += word;
  }
  if (chunk) chunks.push(chunk);
  return chunks.map(text => '          ' + dartString(text)).join('\n');
}
const dart = `// Dihasilkan dari privacy-site/policy.json oleh privacy-site/build.mjs.\nabstract final class PrivacyPolicy {\n  static const updatedOn = ${dartString(policy.effectiveDateLabel)};\n  static const developerName = ${dartString(policy.developerName)};\n  static const supportEmail = ${dartString(policy.supportEmail)};\n  static const sections = <({String title, String body})>[\n` +
  policy.sections.map(section => `    (\n      title: ${dartString(section.title)},\n      body:\n${dartBody(section.paragraphs)},\n    ),`).join('\n') + '\n  ];\n}\n';
await mkdir(path.join(directory, 'dist'), { recursive: true });
await writeFile(path.join(directory, 'dist/index.html'), html, 'utf8');
await writeFile(path.join(root, 'docs/phase6/PRIVACY_POLICY.md'), markdown, 'utf8');
await writeFile(path.join(root, 'lib/features/settings/data/privacy_policy.dart'), dart, 'utf8');
console.log('Generated: privacy-site/dist/index.html, docs/phase6/PRIVACY_POLICY.md, privacy_policy.dart');
