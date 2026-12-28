package gofakeit4cj

import std.collection.ArrayList

// PNG encoder for opaque RGBA images. Output is a standard 8-bit truecolor
// PNG (matching Go image/png's color model for opaque images): scanlines use
// filter type 0 and the zlib stream uses stored deflate blocks, so the bytes
// are valid and decode to the exact pixels, but are not compressed like Go's.

let PNG_SIGNATURE: Array<Byte> = [0x89u8, 0x50u8, 0x4Eu8, 0x47u8, 0x0Du8, 0x0Au8, 0x1Au8, 0x0Au8]
let PNG_TYPE_IHDR: Array<Byte> = [0x49u8, 0x48u8, 0x44u8, 0x52u8]
let PNG_TYPE_IDAT: Array<Byte> = [0x49u8, 0x44u8, 0x41u8, 0x54u8]
let PNG_TYPE_IEND: Array<Byte> = [0x49u8, 0x45u8, 0x4Eu8, 0x44u8]

func pngCrcTable(): Array<UInt32> {
    let table = Array<UInt32>(256, repeat: 0)
    for (n in 0..256) {
        var c: UInt32 = UInt32(n)
        for (_ in 0..8) {
            if ((c & 1u32) != 0u32) {
                c = (c >> 1) ^ 0xEDB88320u32
            } else {
                c = c >> 1
            }
        }
        table[n] = c
    }
    return table
}

func pngCrcUpdate(crc: UInt32, data: Array<Byte>, table: Array<UInt32>): UInt32 {
    var c = crc
    for (value in data) {
        let index = Int64((c ^ UInt32(value)) & 0xFFu32)
        c = (c >> 8) ^ table[index]
    }
    return c
}

func pngAppendU32(out: ArrayList<Byte>, value: UInt32): Unit {
    out.add(UInt8((value >> 24) & 0xFFu32))
    out.add(UInt8((value >> 16) & 0xFFu32))
    out.add(UInt8((value >> 8) & 0xFFu32))
    out.add(UInt8(value & 0xFFu32))
}

func pngPutU32(target: Array<Byte>, offset: Int64, value: UInt32): Unit {
    target[offset] = UInt8((value >> 24) & 0xFFu32)
    target[offset + 1] = UInt8((value >> 16) & 0xFFu32)
    target[offset + 2] = UInt8((value >> 8) & 0xFFu32)
    target[offset + 3] = UInt8(value & 0xFFu32)
}

func pngAppendChunk(out: ArrayList<Byte>, chunkType: Array<Byte>, data: Array<Byte>, table: Array<UInt32>): Unit {
    pngAppendU32(out, UInt32(data.size))
    for (value in chunkType) {
        out.add(value)
    }
    for (value in data) {
        out.add(value)
    }
    var crc: UInt32 = 0xFFFFFFFFu32
    crc = pngCrcUpdate(crc, chunkType, table)
    crc = pngCrcUpdate(crc, data, table)
    pngAppendU32(out, crc ^ 0xFFFFFFFFu32)
}

func pngAdler32(data: Array<Byte>): UInt32 {
    var a: UInt32 = 1
    var b: UInt32 = 0
    for (value in data) {
        a = (a + UInt32(value)) % 65521u32
        b = (b + a) % 65521u32
    }
    return (b << 16) | a
}

func pngAppendZlibStored(out: ArrayList<Byte>, raw: Array<Byte>): Unit {
    out.add(0x78u8)
    out.add(0x01u8)
    var offset = 0
    while (offset < raw.size) {
        var chunkLength = raw.size - offset
        if (chunkLength > 65535) {
            chunkLength = 65535
        }
        if (offset + chunkLength >= raw.size) {
            out.add(0x01u8)
        } else {
            out.add(0x00u8)
        }
        out.add(UInt8(chunkLength & 0xFF))
        out.add(UInt8((chunkLength >> 8) & 0xFF))
        let nlen = 65535 - chunkLength
        out.add(UInt8(nlen & 0xFF))
        out.add(UInt8((nlen >> 8) & 0xFF))
        for (i in offset..offset + chunkLength) {
            out.add(raw[i])
        }
        offset += chunkLength
    }
    pngAppendU32(out, pngAdler32(raw))
}

// Converts the RGBA pixels to RGB scanlines with filter byte 0 (None).
func pngScanlines(image: RGBAImage): Array<Byte> {
    let rowBytes = 1 + image.width * 3
    let raw = Array<Byte>(rowBytes * image.height, repeat: 0u8)
    var wrote = 0
    for (y in 0..image.height) {
        raw[wrote] = 0u8
        wrote++
        let rowStart = y * image.stride
        for (x in 0..image.width) {
            let offset = rowStart + x * 4
            raw[wrote] = image.pixels[offset]
            raw[wrote + 1] = image.pixels[offset + 1]
            raw[wrote + 2] = image.pixels[offset + 2]
            wrote += 3
        }
    }
    return raw
}

func pngEncode(image: RGBAImage): Array<Byte> {
    let out = ArrayList<Byte>()
    for (value in PNG_SIGNATURE) {
        out.add(value)
    }
    let table = pngCrcTable()
    let ihdr = Array<Byte>(13, repeat: 0u8)
    pngPutU32(ihdr, 0, UInt32(image.width))
    pngPutU32(ihdr, 4, UInt32(image.height))
    ihdr[8] = 8u8
    ihdr[9] = 2u8
    pngAppendChunk(out, PNG_TYPE_IHDR, ihdr, table)
    let compressed = ArrayList<Byte>()
    pngAppendZlibStored(compressed, pngScanlines(image))
    pngAppendChunk(out, PNG_TYPE_IDAT, compressed.toArray(), table)
    pngAppendChunk(out, PNG_TYPE_IEND, Array<Byte>(), table)
    return out.toArray()
}
