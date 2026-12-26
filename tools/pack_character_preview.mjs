// Losslessly wrap the engine-rendered PNG frames in an animated PNG.
import { readFileSync, writeFileSync } from 'node:fs'
import { crc32 } from 'node:zlib'
import { strict as assert } from 'node:assert'

const directory = new URL('./_preview/characters/', import.meta.url)
const output = []
const count = 16
const word = n => {
  const value = Buffer.alloc(4)
  value.writeUInt32BE(n)
  return value
}
const chunk = (name, ...parts) => {
  const data = Buffer.concat([Buffer.from(name), ...parts])
  output.push(word(data.length - 4), data, word(crc32(data)))
}
let sequence = 0
let header
for (let f = 0; f < count; f++) {
  const data = readFileSync(new URL('lineup_' + String(f).padStart(2, '0') + '.png', directory))
  for (let p = 8; p < data.length;) {
    const size = data.readUInt32BE(p)
    const type = data.toString('ascii', p + 4, p + 8)
    const payload = data.subarray(p + 8, p + size + 8)
    if (type === 'IHDR') {
      if (f === 0) {
        header = payload
        output.push(data.subarray(0, 8))
        chunk(type, header)
        chunk('acTL', word(count), word(0))
      }
      assert.deepEqual(header, payload)
      chunk('fcTL', word(sequence++), header.subarray(0, 8), word(0), word(0), Buffer.from([0, 1, 0, 10, 0, 0]))
    }
    if (type === 'IDAT') {
      if (f === 0) chunk(type, payload)
      else chunk('fdAT', word(sequence++), payload)
    }
    p += size + 12
  }
}
chunk('IEND')
writeFileSync(new URL('lineup.png', directory), Buffer.concat(output))

