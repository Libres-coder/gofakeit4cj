package gofakeit4cj

import std.collection.ArrayList

// Baseline JPEG encoder for opaque RGBA images, mirroring Go's image/jpeg
// writer at its default quality (75) and fixed 4:2:0 subsampling.
//
// The encoder structure, quantization/Huffman tables, RGB-to-YCbCr conversion,
// integer forward DCT and bit-stream rules follow Go's standard library
// image/jpeg (Copyright (c) 2009 The Go Authors, BSD-3-Clause); the DCT is
// based on the Independent JPEG Group's jfdctint.c. See NOTICE.

let JPEG_UNZIG: Array<Int64> = [
    0, 1, 8, 16, 9, 2, 3, 10,
    17, 24, 32, 25, 18, 11, 4, 5,
    12, 19, 26, 33, 40, 48, 41, 34,
    27, 20, 13, 6, 7, 14, 21, 28,
    35, 42, 49, 56, 57, 50, 43, 36,
    29, 22, 15, 23, 30, 37, 44, 51,
    58, 59, 52, 45, 38, 31, 39, 46,
    53, 60, 61, 54, 47, 55, 62, 63
]

// Unscaled quantization tables in zig-zag order (JPEG spec K.1).
let JPEG_QUANT_LUMA: Array<Int64> = [
    16, 11, 12, 14, 12, 10, 16, 14,
    13, 14, 18, 17, 16, 19, 24, 40,
    26, 24, 22, 22, 24, 49, 35, 37,
    29, 40, 58, 51, 61, 60, 57, 51,
    56, 55, 64, 72, 92, 78, 64, 68,
    87, 69, 55, 56, 80, 109, 81, 87,
    95, 98, 103, 104, 103, 62, 77, 113,
    121, 112, 100, 120, 92, 101, 103, 99
]

let JPEG_QUANT_CHROMA: Array<Int64> = [
    17, 18, 18, 24, 21, 24, 47, 26,
    26, 47, 99, 66, 56, 66, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99
]

// Number of bits needed for values 0..255.
let JPEG_BIT_COUNT: Array<Int64> = [
    0, 1, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4,
    5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5,
    6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6,
    6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6,
    7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7,
    7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7,
    7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7,
    7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7,
    8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8,
    8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8,
    8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8,
    8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8,
    8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8,
    8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8,
    8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8,
    8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8
]

let JPEG_HUFF_LUMA_DC_COUNT: Array<Int64> = [0, 1, 5, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0]
let JPEG_HUFF_LUMA_DC_VALUE: Array<Int64> = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]

let JPEG_HUFF_LUMA_AC_COUNT: Array<Int64> = [0, 2, 1, 3, 3, 2, 4, 3, 5, 5, 4, 4, 0, 0, 1, 125]
let JPEG_HUFF_LUMA_AC_VALUE: Array<Int64> = [
    0x01, 0x02, 0x03, 0x00, 0x04, 0x11, 0x05, 0x12,
    0x21, 0x31, 0x41, 0x06, 0x13, 0x51, 0x61, 0x07,
    0x22, 0x71, 0x14, 0x32, 0x81, 0x91, 0xA1, 0x08,
    0x23, 0x42, 0xB1, 0xC1, 0x15, 0x52, 0xD1, 0xF0,
    0x24, 0x33, 0x62, 0x72, 0x82, 0x09, 0x0A, 0x16,
    0x17, 0x18, 0x19, 0x1A, 0x25, 0x26, 0x27, 0x28,
    0x29, 0x2A, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39,
    0x3A, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49,
    0x4A, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59,
    0x5A, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69,
    0x6A, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79,
    0x7A, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89,
    0x8A, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98,
    0x99, 0x9A, 0xA2, 0xA3, 0xA4, 0xA5, 0xA6, 0xA7,
    0xA8, 0xA9, 0xAA, 0xB2, 0xB3, 0xB4, 0xB5, 0xB6,
    0xB7, 0xB8, 0xB9, 0xBA, 0xC2, 0xC3, 0xC4, 0xC5,
    0xC6, 0xC7, 0xC8, 0xC9, 0xCA, 0xD2, 0xD3, 0xD4,
    0xD5, 0xD6, 0xD7, 0xD8, 0xD9, 0xDA, 0xE1, 0xE2,
    0xE3, 0xE4, 0xE5, 0xE6, 0xE7, 0xE8, 0xE9, 0xEA,
    0xF1, 0xF2, 0xF3, 0xF4, 0xF5, 0xF6, 0xF7, 0xF8,
    0xF9, 0xFA
]

let JPEG_HUFF_CHROMA_DC_COUNT: Array<Int64> = [0, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0]
let JPEG_HUFF_CHROMA_DC_VALUE: Array<Int64> = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]

let JPEG_HUFF_CHROMA_AC_COUNT: Array<Int64> = [0, 2, 1, 2, 4, 4, 3, 4, 7, 5, 4, 4, 0, 1, 2, 119]
let JPEG_HUFF_CHROMA_AC_VALUE: Array<Int64> = [
    0x00, 0x01, 0x02, 0x03, 0x11, 0x04, 0x05, 0x21,
    0x31, 0x06, 0x12, 0x41, 0x51, 0x07, 0x61, 0x71,
    0x13, 0x22, 0x32, 0x81, 0x08, 0x14, 0x42, 0x91,
    0xA1, 0xB1, 0xC1, 0x09, 0x23, 0x33, 0x52, 0xF0,
    0x15, 0x62, 0x72, 0xD1, 0x0A, 0x16, 0x24, 0x34,
    0xE1, 0x25, 0xF1, 0x17, 0x18, 0x19, 0x1A, 0x26,
    0x27, 0x28, 0x29, 0x2A, 0x35, 0x36, 0x37, 0x38,
    0x39, 0x3A, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48,
    0x49, 0x4A, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58,
    0x59, 0x5A, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68,
    0x69, 0x6A, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78,
    0x79, 0x7A, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87,
    0x88, 0x89, 0x8A, 0x92, 0x93, 0x94, 0x95, 0x96,
    0x97, 0x98, 0x99, 0x9A, 0xA2, 0xA3, 0xA4, 0xA5,
    0xA6, 0xA7, 0xA8, 0xA9, 0xAA, 0xB2, 0xB3, 0xB4,
    0xB5, 0xB6, 0xB7, 0xB8, 0xB9, 0xBA, 0xC2, 0xC3,
    0xC4, 0xC5, 0xC6, 0xC7, 0xC8, 0xC9, 0xCA, 0xD2,
    0xD3, 0xD4, 0xD5, 0xD6, 0xD7, 0xD8, 0xD9, 0xDA,
    0xE2, 0xE3, 0xE4, 0xE5, 0xE6, 0xE7, 0xE8, 0xE9,
    0xEA, 0xF2, 0xF3, 0xF4, 0xF5, 0xF6, 0xF7, 0xF8,
    0xF9, 0xFA
]

// Builds a lookup table mapping symbol value to (code length << 24) | code.
func jpegBuildHuffmanLut(count: Array<Int64>, values: Array<Int64>): Array<UInt32> {
    let lut = Array<UInt32>(256, repeat: 0)
    var code: UInt32 = 0
    var k = 0
    for (i in 0..16) {
        let codeBits = UInt32(i + 1) << 24
        for (_ in 0..count[i]) {
            lut[values[k]] = codeBits | code
            code++
            k++
        }
        code = code << 1
    }
    return lut
}

func jpegBuildHuffmanTables(): Array<Array<UInt32>> {
    let tables = Array<Array<UInt32>>(4, repeat: Array<UInt32>())
    tables[0] = jpegBuildHuffmanLut(JPEG_HUFF_LUMA_DC_COUNT, JPEG_HUFF_LUMA_DC_VALUE)
    tables[1] = jpegBuildHuffmanLut(JPEG_HUFF_LUMA_AC_COUNT, JPEG_HUFF_LUMA_AC_VALUE)
    tables[2] = jpegBuildHuffmanLut(JPEG_HUFF_CHROMA_DC_COUNT, JPEG_HUFF_CHROMA_DC_VALUE)
    tables[3] = jpegBuildHuffmanLut(JPEG_HUFF_CHROMA_AC_COUNT, JPEG_HUFF_CHROMA_AC_VALUE)
    return tables
}

// Scales the quantization table for quality 75 (scale factor 50), matching Go's
// Encode with nil options.
func jpegQuantTable(unscaled: Array<Int64>): Array<Byte> {
    let table = Array<Byte>(64, repeat: 0u8)
    for (i in 0..64) {
        table[i] = UInt8((unscaled[i] * 50 + 50) / 100)
    }
    return table
}

// Rounds a / b to the nearest integer (ties away from zero for negatives),
// matching Go's jpeg.div.
func jpegDiv(a: Int64, b: Int64): Int64 {
    if (a >= 0) {
        return (a + (b >> 1)) / b
    }
    return -((-a + (b >> 1)) / b)
}

// Converts RGB to JFIF YCbCr using Go's color.RGBToYCbCr integer formulas.
func jpegRgbToYCbCr(r: Byte, g: Byte, b: Byte): (Int64, Int64, Int64) {
    let r1 = Int64(r)
    let g1 = Int64(g)
    let b1 = Int64(b)
    let yy = (19595 * r1 + 38470 * g1 + 7471 * b1 + 32768) >> 16
    var cb = (-11056 * r1 - 21712 * g1 + 32768 * b1 + 8421376) >> 16
    if (cb > 255) {
        cb = 255
    }
    var cr = (32768 * r1 - 27440 * g1 - 5328 * b1 + 8421376) >> 16
    if (cr > 255) {
        cr = 255
    }
    return (yy, cb, cr)
}

// Forward DCT pass 1 (rows), ported from Go's jpeg.fdct, which is based on IJG
// jfdctint.c. Results stay scaled by 4.
func jpegFdctRows(block: Array<Int64>): Unit {
    for (y in 0..8) {
        let row = y * 8
        let x0 = block[row]
        let x1 = block[row + 1]
        let x2 = block[row + 2]
        let x3 = block[row + 3]
        let x4 = block[row + 4]
        let x5 = block[row + 5]
        let x6 = block[row + 6]
        let x7 = block[row + 7]

        var tmp0 = x0 + x7
        var tmp1 = x1 + x6
        var tmp2 = x2 + x5
        var tmp3 = x3 + x4
        var tmp10 = tmp0 + tmp3
        var tmp12 = tmp0 - tmp3
        var tmp11 = tmp1 + tmp2
        var tmp13 = tmp1 - tmp2
        tmp0 = x0 - x7
        tmp1 = x1 - x6
        tmp2 = x2 - x5
        tmp3 = x3 - x4

        block[row] = (tmp10 + tmp11 - 1024) << 2
        block[row + 4] = (tmp10 - tmp11) << 2
        var z1 = (tmp12 + tmp13) * 4433
        z1 += 1024
        block[row + 2] = (z1 + tmp12 * 6270) >> 11
        block[row + 6] = (z1 - tmp13 * 15137) >> 11

        tmp10 = tmp0 + tmp3
        tmp11 = tmp1 + tmp2
        tmp12 = tmp0 + tmp2
        tmp13 = tmp1 + tmp3
        z1 = (tmp12 + tmp13) * 9633
        z1 += 1024
        tmp0 *= 12299
        tmp1 *= 25172
        tmp2 *= 16819
        tmp3 *= 2446
        tmp10 *= -7373
        tmp11 *= -20995
        tmp12 *= -3196
        tmp13 *= -16069
        tmp12 += z1
        tmp13 += z1
        block[row + 1] = (tmp0 + tmp10 + tmp12) >> 11
        block[row + 3] = (tmp1 + tmp11 + tmp13) >> 11
        block[row + 5] = (tmp2 + tmp11 + tmp12) >> 11
        block[row + 7] = (tmp3 + tmp10 + tmp13) >> 11
    }
}

// Forward DCT pass 2 (columns), ported from Go's jpeg.fdct.
func jpegFdctColumns(block: Array<Int64>): Unit {
    for (x in 0..8) {
        var tmp0 = block[x] + block[56 + x]
        var tmp1 = block[8 + x] + block[48 + x]
        var tmp2 = block[16 + x] + block[40 + x]
        var tmp3 = block[24 + x] + block[32 + x]
        var tmp10 = tmp0 + tmp3 + 2
        var tmp12 = tmp0 - tmp3
        var tmp11 = tmp1 + tmp2
        var tmp13 = tmp1 - tmp2
        tmp0 = block[x] - block[56 + x]
        tmp1 = block[8 + x] - block[48 + x]
        tmp2 = block[16 + x] - block[40 + x]
        tmp3 = block[24 + x] - block[32 + x]

        block[x] = (tmp10 + tmp11) >> 2
        block[32 + x] = (tmp10 - tmp11) >> 2
        var z1 = (tmp12 + tmp13) * 4433
        z1 += 16384
        block[16 + x] = (z1 + tmp12 * 6270) >> 15
        block[48 + x] = (z1 - tmp13 * 15137) >> 15

        tmp10 = tmp0 + tmp3
        tmp11 = tmp1 + tmp2
        tmp12 = tmp0 + tmp2
        tmp13 = tmp1 + tmp3
        z1 = (tmp12 + tmp13) * 9633
        z1 += 16384
        tmp0 *= 12299
        tmp1 *= 25172
        tmp2 *= 16819
        tmp3 *= 2446
        tmp10 *= -7373
        tmp11 *= -20995
        tmp12 *= -3196
        tmp13 *= -16069
        tmp12 += z1
        tmp13 += z1
        block[8 + x] = (tmp0 + tmp10 + tmp12) >> 15
        block[24 + x] = (tmp1 + tmp11 + tmp13) >> 15
        block[40 + x] = (tmp2 + tmp11 + tmp12) >> 15
        block[56 + x] = (tmp3 + tmp10 + tmp13) >> 15
    }
}

func jpegFdct(block: Array<Int64>): Unit {
    jpegFdctRows(block)
    jpegFdctColumns(block)
}

// avg2 folds four 8x8 Cb/Cr blocks into one 8x8 block by averaging each 2x2
// group (Go's jpeg.scale).
func jpegScaleChroma(dst: Array<Int64>, src: Array<Array<Int64>>): Unit {
    for (i in 0..4) {
        let dstOff = ((i & 2) << 4) | ((i & 1) << 2)
        for (y in 0..4) {
            for (x in 0..4) {
                let j = 16 * y + 2 * x
                let sum = src[i][j] + src[i][j + 1] + src[i][j + 8] + src[i][j + 9]
                dst[8 * y + x + dstOff] = (sum + 2) >> 2
            }
        }
    }
}

class JpegEncoder {
    let out: ArrayList<Byte>
    let quant: Array<Array<Byte>>
    let huff: Array<Array<UInt32>>
    var bits: UInt32
    var nBits: Int64

    init() {
        this.out = ArrayList<Byte>()
        this.quant = [jpegQuantTable(JPEG_QUANT_LUMA), jpegQuantTable(JPEG_QUANT_CHROMA)]
        this.huff = jpegBuildHuffmanTables()
        this.bits = 0
        this.nBits = 0
    }

    func writeByte(value: Int64): Unit {
        out.add(UInt8(value))
    }

    func writeMarkerHeader(marker: Int64, length: Int64): Unit {
        writeByte(0xFF)
        writeByte(marker)
        writeByte(length >> 8)
        writeByte(length & 0xFF)
    }

    func writeBytes(values: Array<Byte>): Unit {
        for (value in values) {
            out.add(value)
        }
    }

    func writeDqt(): Unit {
        writeMarkerHeader(0xDB, 2 + 2 * (1 + 64))
        for (i in 0..2) {
            writeByte(i)
            writeBytes(quant[i])
        }
    }

    func writeSof0(width: Int64, height: Int64): Unit {
        writeMarkerHeader(0xC0, 8 + 3 * 3)
        writeByte(8)
        writeByte(height >> 8)
        writeByte(height & 0xFF)
        writeByte(width >> 8)
        writeByte(width & 0xFF)
        writeByte(3)
        let sampling: Array<Int64> = [0x22, 0x11, 0x11]
        let tables: Array<Int64> = [0, 1, 1]
        for (i in 0..3) {
            writeByte(i + 1)
            writeByte(sampling[i])
            writeByte(tables[i])
        }
    }

    func writeDht(): Unit {
        let specs: Array<(Array<Int64>, Array<Int64>)> = [
            (JPEG_HUFF_LUMA_DC_COUNT, JPEG_HUFF_LUMA_DC_VALUE),
            (JPEG_HUFF_LUMA_AC_COUNT, JPEG_HUFF_LUMA_AC_VALUE),
            (JPEG_HUFF_CHROMA_DC_COUNT, JPEG_HUFF_CHROMA_DC_VALUE),
            (JPEG_HUFF_CHROMA_AC_COUNT, JPEG_HUFF_CHROMA_AC_VALUE)
        ]
        let ids: Array<Int64> = [0x00, 0x10, 0x01, 0x11]
        var length = 2
        for (spec in specs) {
            length += 1 + 16 + spec[1].size
        }
        writeMarkerHeader(0xC4, length)
        for (i in 0..4) {
            writeByte(ids[i])
            for (count in specs[i][0]) {
                writeByte(count)
            }
            for (value in specs[i][1]) {
                writeByte(value)
            }
        }
    }

    func emit(bitsValue: UInt32, bitCount: Int64): Unit {
        let total = UInt32(bitCount) + UInt32(nBits)
        var value = bitsValue << (32u32 - total)
        value = value | bits
        var remaining = Int64(total)
        while (remaining >= 8) {
            let byteValue = UInt8(value >> 24)
            out.add(byteValue)
            if (byteValue == 0xFFu8) {
                out.add(0u8)
            }
            value = value << 8
            remaining -= 8
        }
        bits = value
        nBits = remaining
    }

    func emitHuff(table: Int64, value: Int64): Unit {
        let entry = huff[table][value]
        emit(entry & 0xFFFFFFu32, Int64(entry >> 24))
    }

    func emitHuffRle(table: Int64, runLength: Int64, value: Int64): Unit {
        var a = value
        var b = value
        if (a < 0) {
            a = -value
            b = value - 1
        }
        var bitCount = 0
        if (a < 256) {
            bitCount = JPEG_BIT_COUNT[a]
        } else {
            bitCount = 8 + JPEG_BIT_COUNT[a >> 8]
        }
        emitHuff(table, (runLength << 4) | bitCount)
        if (bitCount > 0) {
            let mask = (Int64(1) << bitCount) - 1
            emit(UInt32(b & mask), bitCount)
        }
    }

    func writeBlock(block: Array<Int64>, quantIndex: Int64, prevDC: Int64): Int64 {
        jpegFdct(block)
        return emitBlockCoefficients(block, quantIndex, prevDC)
    }

    func emitBlockCoefficients(block: Array<Int64>, quantIndex: Int64, prevDC: Int64): Int64 {
        let dc = jpegDiv(block[0], 8 * Int64(quant[quantIndex][0]))
        emitHuffRle(2 * quantIndex, 0, dc - prevDC)
        let acTable = 2 * quantIndex + 1
        var runLength = 0
        for (zig in 1..64) {
            let ac = jpegDiv(block[JPEG_UNZIG[zig]], 8 * Int64(quant[quantIndex][zig]))
            if (ac == 0) {
                runLength++
            } else {
                while (runLength > 15) {
                    emitHuff(acTable, 0xF0)
                    runLength -= 16
                }
                emitHuffRle(acTable, runLength, ac)
                runLength = 0
            }
        }
        if (runLength > 0) {
            emitHuff(acTable, 0)
        }
        return dc
    }

    func rgbaToYCbCr(image: RGBAImage, px: Int64, py: Int64, yBlock: Array<Int64>, cbBlock: Array<Int64>, crBlock: Array<Int64>): Unit {
        let xmax = image.width - 1
        let ymax = image.height - 1
        for (j in 0..8) {
            var sy = py + j
            if (sy > ymax) {
                sy = ymax
            }
            for (i in 0..8) {
                var sx = px + i
                if (sx > xmax) {
                    sx = xmax
                }
                let offset = sy * image.stride + sx * 4
                let (yy, cb, cr) = jpegRgbToYCbCr(image.pixels[offset], image.pixels[offset + 1], image.pixels[offset + 2])
                yBlock[8 * j + i] = yy
                cbBlock[8 * j + i] = cb
                crBlock[8 * j + i] = cr
            }
        }
    }

    func writeSos(image: RGBAImage): Unit {
        writeMarkerHeader(0xDA, 12)
        let header: Array<Int64> = [3, 1, 0, 2, 0x11, 3, 0x11, 0, 0x3F, 0]
        for (value in header) {
            writeByte(value)
        }
        var yBlock = Array<Int64>(64, repeat: 0)
        let cbBlocks = Array<Array<Int64>>(4, repeat: Array<Int64>())
        let crBlocks = Array<Array<Int64>>(4, repeat: Array<Int64>())
        for (i in 0..4) {
            cbBlocks[i] = Array<Int64>(64, repeat: 0)
            crBlocks[i] = Array<Int64>(64, repeat: 0)
        }
        var prevY = 0
        var prevCb = 0
        var prevCr = 0
        var y = 0
        while (y < image.height) {
            var x = 0
            while (x < image.width) {
                for (i in 0..4) {
                    let xOff = (i & 1) * 8
                    let yOff = ((i & 2) >> 1) * 8
                    rgbaToYCbCr(image, x + xOff, y + yOff, yBlock, cbBlocks[i], crBlocks[i])
                    prevY = writeBlock(yBlock, 0, prevY)
                }
                jpegScaleChroma(yBlock, cbBlocks)
                prevCb = writeBlock(yBlock, 1, prevCb)
                jpegScaleChroma(yBlock, crBlocks)
                prevCr = writeBlock(yBlock, 1, prevCr)
                yBlock = Array<Int64>(64, repeat: 0)
                x += 16
            }
            y += 16
        }
        emit(0x7F, 7)
    }

    func encodeImage(image: RGBAImage): Unit {
        writeByte(0xFF)
        writeByte(0xD8)
        writeDqt()
        writeSof0(image.width, image.height)
        writeDht()
        writeSos(image)
        writeByte(0xFF)
        writeByte(0xD9)
    }
}

func jpegEncode(image: RGBAImage): Array<Byte> {
    let encoder = JpegEncoder()
    encoder.encodeImage(image)
    return encoder.out.toArray()
}
