// Memeriksa dokumen: tautan rusak, dokumen level lengkap, dan ID yang tidak ada di Kontrak Inti.
// Jalankan dari akar repo: node tools/check-docs.mjs
import { readFileSync, readdirSync, existsSync, statSync } from "node:fs";
import { join, dirname, resolve, relative } from "node:path";

const root = resolve(import.meta.dirname, "..");
const skip = new Set([".git", "node_modules", ".obsidian", "Packages"]);
const walk = (d) => readdirSync(d).flatMap((n) => {
  if (skip.has(n)) return [];
  const p = join(d, n);
  return statSync(p).isDirectory() ? walk(p) : [p];
});
const files = walk(root).filter((f) => f.endsWith(".md"));
const problems = [];
const say = (f, line, msg) => problems.push(`${relative(root, f).replaceAll("\\", "/")}:${line}  ${msg}`);

const kontrak = readFileSync(join(root, "docs/00-Dasar/Kontrak-Inti.md"), "utf8");
const section = (n) => (kontrak.split(new RegExp(`^## ${n}\\. `, "m"))[1] ?? "").split(/^## /m)[0];
const ids = (n) => [...section(n).matchAll(/^\| `(\w+)`/gm)].map((m) => m[1]);
const machines = ids(6), illnesses = ids(7);
const levels = [...section(8).matchAll(/^\| (L\d\d) \| ([^|]+?) \|/gm)].map((m) => [m[1], m[2].replace(" (Ujian)", "")]);

const slug = (h) => h.trim().toLowerCase().replace(/[`*]/g, "").replace(/[^\p{L}\p{N}\s_-]/gu, "").replace(/\s/g, "-");
const anchors = new Map();
const headings = (f) => {
  if (!anchors.has(f)) anchors.set(f, new Set([...readFileSync(f, "utf8").matchAll(/^#{1,6} (.+)$/gm)].map((m) => slug(m[1]))));
  return anchors.get(f);
};

for (const f of files) {
  let fence = false;
  readFileSync(f, "utf8").split("\n").forEach((text, i) => {
    if (/^\s*```/.test(text)) { fence = !fence; return; }
    if (fence) return;
    const plain = text.replace(/`[^`]*`/g, "");
    if (/\[\[[^\]]+\]\]/.test(plain) && !f.includes("Templates")) say(f, i + 1, "pakai tautan markdown biasa, bukan [[wikilink]]");
    for (const m of plain.matchAll(/\]\(<?([^)>\s]+)>?\)/g)) {
      const link = decodeURIComponent(m[1]);
      if (/^(https?:|mailto:|obsidian:)/.test(link)) continue;
      const [path, hash] = link.split("#");
      const target = path ? resolve(dirname(f), path) : f;
      if (!existsSync(target)) say(f, i + 1, `tautan rusak: ${link}`);
      else if (hash && target.endsWith(".md") && !headings(target).has(hash.toLowerCase())) say(f, i + 1, `judul tidak ada: ${link}`);
    }
    for (const m of plain.matchAll(/\bL(\d\d)\b/g)) if (+m[1] < 1 || +m[1] > levels.length) say(f, i + 1, `level tidak dikenal: L${m[1]}`);
    if (/\b(TODO|TBD|lorem ipsum)\b/.test(plain) && !/Templates|AGENTS|skills/.test(f)) say(f, i + 1, "masih ada penanda kosong (TODO/TBD)");
  });
}

const levelDir = join(root, "docs/02-Level");
for (const [id, name] of levels) {
  const file = readdirSync(levelDir).find((n) => n.startsWith(id));
  if (!file) { say(levelDir, 0, `dokumen ${id} belum ada`); continue; }
  if (!readFileSync(join(levelDir, file), "utf8").includes(name)) say(join(levelDir, file), 1, `nama level harus "${name}"`);
}
const need = (path, list, what) => {
  const p = join(root, path);
  if (!existsSync(p)) return say(p, 0, "dokumen belum ada");
  const t = readFileSync(p, "utf8");
  for (const id of list) if (!t.includes("`" + id + "`")) say(p, 0, `${what} \`${id}\` belum dibahas`);
};
need("docs/01-Desain/Mesin.md", machines, "mesin");
need("docs/01-Desain/Pasien-dan-Penyakit.md", illnesses, "penyakit");

const events = [...(section(8).match(/ID kekacauan[^\n]*/)?.[0] ?? "").matchAll(/`(\w+)` L\d\d/g)].map((m) => m[1]);
need("docs/01-Desain/Chaos.md", events, "kekacauan");

// Data level di dokumen: hanya memakai ID yang dikenal, dan pembuatnya sama dengan pembagian di Kontrak Inti.
const potions = ["Blue", "Yellow", "Pink", "Green", "Purple", "Orange"];
const known = new Set([...machines, ...illnesses, ...events, ...potions, "Cast", "Potion"]);
const owner = new Map();
for (const row of section(12).matchAll(/^\| \*\*M\d[^|]*\| ([^|]*) \| ([^|]*) \|/gm)) {
  for (const m of row[1].matchAll(/L\d\d/g)) owner.set(m[0], "Dhanes");
  for (const m of row[2].matchAll(/L\d\d/g)) owner.set(m[0], "Alek");
}
for (const [id] of levels) {
  const name = readdirSync(levelDir).find((n) => n.startsWith(id));
  if (!name) continue;
  const file = join(levelDir, name), text = readFileSync(file, "utf8");
  const data = text.split("## Data level")[1] ?? "";
  if (!data.includes(`id = "${id}"`)) say(file, 0, "bagian Data level kosong atau ID-nya salah");
  for (const m of data.matchAll(/\b(?:id|illness|potion|startAt|target|event|xrayResult) = "(\w+)"/g))
    if (m[1] !== id && !known.has(m[1])) say(file, 0, `ID tidak dikenal di Data level: ${m[1]}`);
  if (!owner.has(id)) say(file, 0, "belum punya pembuat di Kontrak Inti bagian 12");
  else if (!new RegExp(`\\| Pembuat \\| \\*{0,2}${owner.get(id)}`).test(text)) say(file, 0, `Pembuat harus ${owner.get(id)}`);
}

// Satu level, mesin, task, atau kekacauan tidak boleh ada di Wilayah dua orang.
const area = (who) => {
  const text = readFileSync(join(root, `docs/06-Kerja/Tugas-${who}.md`), "utf8");
  return new Set([...text.matchAll(/\*\*Wilayah:\*\*([^\n]*)/g)].flatMap((m) =>
    [...m[1].matchAll(/(Levels|maps|Machines|Tasks|Events)\/(?:\{([^}]*)\}|(\w+))/g)].flatMap((x) => (x[2] ?? x[3]).split(",").map((n) => x[1] + "/" + n.trim()))));
};
const mine = area("Dhanes"), theirs = area("Alek");
for (const a of mine) if (theirs.has(a)) say(join(root, "docs/06-Kerja/Board.md"), 0, `dipegang dua orang: ${a}`);
for (const id of machines) if (!mine.has("Machines/" + id) && !theirs.has("Machines/" + id)) say(join(root, "docs/06-Kerja/Board.md"), 0, `mesin tanpa pembuat: ${id}`);
for (const id of events) if (!mine.has("Events/" + id) && !theirs.has("Events/" + id)) say(join(root, "docs/06-Kerja/Board.md"), 0, `kekacauan tanpa pembuat: ${id}`);

const types = join(root, "src/shared/Types.luau");
if (existsSync(types)) {
  const t = readFileSync(types, "utf8");
  for (const id of [...machines, ...illnesses, ...events]) if (!t.includes(`"${id}"`)) say(types, 0, `ID "${id}" belum ada di Types.luau`);
}

console.log(`${files.length} dokumen, ${levels.length} level, ${machines.length} mesin, ${illnesses.length} penyakit, ${events.length} kekacauan diperiksa.`);
if (problems.length) { console.log(problems.join("\n")); console.log(`\n${problems.length} masalah.`); process.exit(1); }
console.log("Semua beres.");
