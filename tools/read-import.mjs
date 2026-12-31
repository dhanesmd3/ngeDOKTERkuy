// Membaca hasil impor Studio (.rbxm, .rbxmx, .rbxlx, atau .txt dari tools/read-import.luau), mencocokkannya dengan build/impor/<paket>.json,
// lalu mencetak baris untuk src/shared/Assets.luau. node tools/read-import.mjs build/impor/hasil.rbxm [Lobby_Pack]
import { execFileSync } from 'node:child_process'
import fs from 'node:fs'
import path from 'node:path'

const [file, pack = 'Lobby_Pack'] = process.argv.slice(2)
if (!file || !fs.existsSync(file)) throw Error('Berkas tidak ada: ' + file)
const root = path.resolve(import.meta.dirname, '..')
const wanted = JSON.parse(fs.readFileSync(path.join(root, 'build/impor', pack + '.json'), 'utf8'))

const found = {}
const add = (name, id, size, frame) => {
  const turned = !!frame && [1, 0, 0, 0, 1, 0, 0, 0, 1].some((v, i) => Math.abs(v - frame[i + 3]) > 0.01)
  ;(found[name] ??= []).push({ id, size, at: frame?.slice(0, 3), turned })
}
if (/\.txt$/.test(file)) {
  for (const line of fs.readFileSync(file, 'utf8').split(/\r?\n/)) {
    const [name, id, ...rest] = line.trim().split('|')
    const numbers = rest.map(Number)
    if (numbers.length === 15) add(name, id.match(/\d+/)?.[0], numbers.slice(0, 3), numbers.slice(3))
  }
} else readModel()

function readModel() {
const place = /\.rbxlx?$/.test(file)
const work = path.join(root, 'build/impor/baca')
fs.mkdirSync(work, { recursive: true })
let xmlFile = file
if (!/x$/.test(file)) {
  // Rojo turns the binary model into text. A binary place has to be saved from Studio as .rbxlx instead.
  if (place) throw Error('Simpan sebagai .rbxm, .rbxmx, atau .rbxlx')
  fs.writeFileSync(path.join(work, 'default.project.json'), JSON.stringify({ name: 'Import', tree: { $path: path.resolve(file) } }))
  xmlFile = path.join(work, 'hasil.rbxmx')
  execFileSync('rojo', ['build', path.join(work, 'default.project.json'), '-o', xmlFile], { stdio: ['ignore', 'ignore', 'inherit'] })
}
const xml = fs.readFileSync(xmlFile, 'utf8')
for (const block of xml.split('<Item class="MeshPart"').slice(1)) {
  const props = block.slice(0, block.indexOf('</Properties>'))
  const name = props.match(/<string name="Name">([^<]*)</)?.[1]
  const id = props.match(/name="Mesh(?:Id|Content)">[\s\S]*?(?:rbxassetid:\/\/|[?&]id=)(\d+)/)?.[1]
  const vector = key => {
    const v = props.match(new RegExp(`name="${key}">\\s*<X>([^<]*)</X>\\s*<Y>([^<]*)</Y>\\s*<Z>([^<]*)</Z>`, 'i'))
    return v && v.slice(1, 4).map(Number)
  }
  const frame = props.match(/name="CFrame">([\s\S]*?)<\/CoordinateFrame>/)?.[1]
  const numbers = frame && ['X', 'Y', 'Z', 'R00', 'R01', 'R02', 'R10', 'R11', 'R12', 'R20', 'R21', 'R22'].map(k => Number(frame.match(new RegExp(`<${k}>([^<]*)<`))[1]))
  add(name, id, vector('size'), numbers)
}
}

const problems = []
const lines = []
const vec = v => `Vector3.new(${v.join(', ')})`
// Studio turns every model half a turn: +Z in the json becomes -Z, the way characters look. The map and the clothes
// count on that. The layout inside an asset (a door next to its car) shows which way it went.
const turnedOffset = v => [v[0] ? -v[0] : 0, v[1], v[2] ? -v[2] : 0]
for (const [name, want] of Object.entries(wanted)) {
  const main = name.split('_').slice(0, 2).join('_')
  const a = found[main]?.[0]?.at, b = found[name]?.[0]?.at
  if (name === main || !a || !b) continue
  const expected = turnedOffset(want.offset.map((v, i) => v - wanted[main].offset[i]))
  if (expected.some((v, i) => Math.abs(v - (b[i] - a[i])) > 0.02)) problems.push(`${name}: arah impor berbeda, letaknya ${b.map((v, i) => (v - a[i]).toFixed(2))} dari ${main}, seharusnya ${expected.map(v => v.toFixed(2))}`)
}
for (const [name, want] of Object.entries(wanted)) {
  const got = found[name]?.[0]
  if (!got) { problems.push(`${name}: tidak ada di hasil impor`); continue }
  if (!got.id) problems.push(`${name}: belum punya MeshId`)
  if (found[name].length > 1) problems.push(`${name}: ada ${found[name].length} buah, dipakai yang pertama`)
  if (got.turned) problems.push(`${name}: berputar setelah impor`)
  if (got.size && got.size.some((v, i) => Math.abs(v - want.size[i]) > 0.02)) problems.push(`${name}: ukuran ${got.size.map(v => v.toFixed(2))}, seharusnya ${want.size}`)
  if (got.id) lines.push(`\t${name} = { id = "rbxassetid://${got.id}", size = ${vec(want.size)}, offset = ${vec(turnedOffset(want.offset))} },`)
}
for (const name in found) if (!wanted[name]) problems.push(`${name}: mesh ini tidak dikenal`)
const out = path.join(root, 'build/impor/assets-lines.luau')
fs.writeFileSync(out, lines.join('\n') + '\n')
console.log(`${lines.length} dari ${Object.keys(wanted).length} mesh punya ID. Ditulis ke ${path.relative(root, out)}`)
console.log(problems.length ? 'MASALAH:\n  ' + problems.join('\n  ') : 'Ukuran, arah, dan nama cocok.')
process.exitCode = problems.length ? 1 : 0
