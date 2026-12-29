package gofakeit4cj.test

import gofakeit4cj.*

import std.collection.ArrayList
import std.unittest.*
import std.unittest.testmacro.*

// Tests for rgba_image.cj, jpeg_encoder.cj and png_encoder.cj (upstream image.go),
// including the imagejpeg/imagepng lookup entries and template wrappers.

func testImagePattern(w: Int64, h: Int64): RGBAImage {
    let pixels = Array<Byte>(w * h * 4, repeat: 0u8)
    for (y in 0..h) {
        for (x in 0..w) {
            let off = (y * w + x) * 4
            pixels[off] = UInt8((x * 37 + y * 17 + 11) % 256)
            pixels[off + 1] = UInt8((x * 13 + y * 29 + 5) % 256)
            pixels[off + 2] = UInt8((x * 7 + y * 41 + 3) % 256)
            pixels[off + 3] = 255u8
        }
    }
    return RGBAImage(w, h, pixels)
}

func testByteChecksum(data: Array<Byte>): Int64 {
    var hash = 0
    for (value in data) {
        hash = (hash * 131 + Int64(value)) % 1000000007
    }
    return hash
}

func testReadU32(data: Array<Byte>, offset: Int64): Int64 {
    return Int64(data[offset]) * 16777216 + Int64(data[offset + 1]) * 65536 + Int64(data[offset + 2]) * 256 + Int64(data[offset + 3])
}

func testSliceBytes(data: Array<Byte>, from: Int64, to: Int64): Array<Byte> {
    return data[from..to]
}

func testBytesText(data: Array<Byte>): String {
    let sb = StringBuilder()
    for (value in data) {
        sb.append(Rune(UInt32(value)))
    }
    return sb.toString()
}

func testPngChunkCrc(data: Array<Byte>, start: Int64, length: Int64, table: Array<UInt32>): Bool {
    let chunkType = testSliceBytes(data, start + 4, start + 8)
    let chunkData = testSliceBytes(data, start + 8, start + 8 + length)
    var crc: UInt32 = 0xFFFFFFFFu32
    crc = pngCrcUpdate(crc, chunkType, table)
    crc = pngCrcUpdate(crc, chunkData, table)
    crc = crc ^ 0xFFFFFFFFu32
    let expected = testReadU32(data, start + 8 + length)
    return Int64(crc) == expected
}

// Verifies header, chunk CRCs, stored deflate blocks, Adler-32 and scanlines.
func testCheckPng(data: Array<Byte>, image: RGBAImage): Unit {
    @Expect(data.size >= 33, true)
    for (i in 0..8) {
        @Expect(Int64(data[i]), Int64(PNG_SIGNATURE[i]))
    }
    let table = pngCrcTable()
    let ihdrLength = testReadU32(data, 8)
    @Expect(ihdrLength, 13)
    @Expect(testBytesText(testSliceBytes(data, 12, 16)), "IHDR")
    @Expect(testPngChunkCrc(data, 8, ihdrLength, table), true)
    @Expect(testReadU32(data, 16), image.width)
    @Expect(testReadU32(data, 20), image.height)
    @Expect(Int64(data[24]), 8)
    @Expect(Int64(data[25]), 2)
    var pos = 8 + 12 + ihdrLength
    @Expect(testBytesText(testSliceBytes(data, pos + 4, pos + 8)), "IDAT")
    let idatLength = testReadU32(data, pos)
    @Expect(testPngChunkCrc(data, pos, idatLength, table), true)
    let zlib = testSliceBytes(data, pos + 8, pos + 8 + idatLength)
    @Expect(Int64(zlib[0]), 0x78)
    @Expect(Int64(zlib[1]), 0x01)
    let rawList = ArrayList<Byte>()
    var z = 2
    var done = false
    while (!done) {
        let header = Int64(zlib[z])
        @Expect(header & 6, 0)
        let length = Int64(zlib[z + 1]) + Int64(zlib[z + 2]) * 256
        let nlength = Int64(zlib[z + 3]) + Int64(zlib[z + 4]) * 256
        @Expect(length + nlength, 65535)
        z += 5
        for (i in z..z + length) {
            rawList.add(zlib[i])
        }
        z += length
        done = (header & 1) != 0
    }
    let raw = rawList.toArray()
    @Expect(Int64(pngAdler32(raw)), testReadU32(zlib, z))
    let rowBytes = 1 + image.width * 3
    @Expect(raw.size, rowBytes * image.height)
    for (y in 0..image.height) {
        @Expect(Int64(raw[y * rowBytes]), 0)
        for (x in 0..image.width) {
            let pixelOffset = y * image.stride + x * 4
            let rawOffset = y * rowBytes + 1 + x * 3
            for (c in 0..3) {
                @Expect(raw[rawOffset + c], image.pixels[pixelOffset + c])
            }
        }
    }
    pos += 12 + idatLength
    @Expect(testReadU32(data, pos), 0)
    @Expect(testBytesText(testSliceBytes(data, pos + 4, pos + 8)), "IEND")
    @Expect(testPngChunkCrc(data, pos, 0, table), true)
    @Expect(pos + 12, data.size)
}

@Test
class ImageTest {
    @TestCase
    func testImagePixelsAndRgbaAccess(): Unit {
        let f = Faker(9401)
        let img = f.image(2, 2)
        let ref = Faker(9401)
        for (x in 0..2) {
            for (y in 0..2) {
                let r = UInt8(ref.number(0, 255))
                let g = UInt8(ref.number(0, 255))
                let b = UInt8(ref.number(0, 255))
                let (ar, ag, ab, aa) = img.rgbaAt(x, y)
                @Expect(ar, r)
                @Expect(ag, g)
                @Expect(ab, b)
                @Expect(aa, 255u8)
            }
        }
        @Expect(img.width, 2)
        @Expect(img.height, 2)
        @Expect(img.stride, 8)
        @Expect(img.pixels.size, 16)
        let (zr, zg, zb, za) = img.rgbaAt(-1, 0)
        @Expect(zr, 0u8)
        @Expect(zg, 0u8)
        @Expect(zb, 0u8)
        @Expect(za, 0u8)
        let (or_, og, ob, oa) = img.rgbaAt(2, 2)
        @Expect(or_, 0u8)
        @Expect(og, 0u8)
        @Expect(ob, 0u8)
        @Expect(oa, 0u8)
        let (br, bg, bb, ba) = img.rgbaAt(0, 1)
        @Expect(ba, 255u8)
        img.setRGBA(0, 1, 1u8, 2u8, 3u8, 4u8)
        let (cr, cg, cb, ca) = img.rgbaAt(0, 1)
        @Expect(cr, 1u8)
        @Expect(cg, 2u8)
        @Expect(cb, 3u8)
        @Expect(ca, 4u8)
        @Expect(br != 1u8 || bg != 2u8 || bb != 3u8 || ba != 4u8, true)
        img.setRGBA(-1, 0, 9u8, 9u8, 9u8, 9u8)
        img.setRGBA(0, 2, 9u8, 9u8, 9u8, 9u8)
        let (_, _, _, firstAlpha) = img.rgbaAt(0, 1)
        @Expect(firstAlpha, 4u8)
        let same = Faker(9401).image(2, 2)
        let again = Faker(9401).image(2, 2)
        let sameText = same.toString()
        let againText = again.toString()
        @Expect(sameText, againText)
        @Expect(same.pixels[0], img.pixels[0])
        let one = Faker(9402).image(1, 1)
        let oneText = one.toString()
        @Assert(oneText.startsWith("&{[") && oneText.endsWith(" 4 (0,0)-(1,1)}"))
        let empty = Faker(9403).image(0, 0)
        let emptyText = empty.toString()
        @Expect(emptyText, "&{[] 0 (0,0)-(0,0)}")
        @Expect(empty.pixels.size, 0)
    }

    @TestCase
    func testImageDimensionValidation(): Unit {
        let f = Faker(9404)
        var thrown = 0
        try {
            let _ = f.image(-1, 1)
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message.contains("huge or negative dimensions"), true)
        }
        try {
            let _ = f.image(1, -1)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.image(Int64.Max, 2)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.image(Int64.Max, 0)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.imageJpeg(-1, 1)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.imagePng(1, -1)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        @Expect(thrown, 6)
        let wide = Faker(9421).image(3, 0)
        @Expect(wide.width, 3)
        @Expect(wide.height, 0)
        @Expect(wide.pixels.size, 0)
        let wideText = wide.toString()
        @Expect(wideText, "&{[] 12 (0,0)-(3,0)}")
    }

    @TestCase
    func testJpegBytesMatchGoEncoder(): Unit {
        let expected: Array<(Int64, Int64, Int64, Int64)> = [
            (1, 1, 450444807, 597),
            (2, 1, 112886600, 612),
            (1, 2, 776184798, 614),
            (8, 8, 974131227, 679),
            (17, 13, 730202723, 819),
            (32, 24, 243620539, 1122)
        ]
        for (item in expected) {
            let image = testImagePattern(item[0], item[1])
            let encoded = jpegEncode(image)
            @Expect(encoded.size, item[3])
            @Expect(testByteChecksum(encoded), item[2])
            @Expect(Int64(encoded[0]), 255)
            @Expect(Int64(encoded[1]), 216)
            @Expect(Int64(encoded[encoded.size - 2]), 255)
            @Expect(Int64(encoded[encoded.size - 1]), 217)
        }
        let f1 = Faker(9405)
        let f2 = Faker(9405)
        let a = f1.imageJpeg(12, 9)
        let b = f2.imageJpeg(12, 9)
        @Expect(a.size, b.size)
        @Expect(testByteChecksum(a), testByteChecksum(b))
        let c = Faker(9406).imageJpeg(12, 9)
        @Expect(testByteChecksum(a) != testByteChecksum(c), true)
        let tiny = Faker(9407).imageJpeg(1, 1)
        @Expect(tiny.size > 500, true)
        let (redY, redCb, redCr) = jpegRgbToYCbCr(255u8, 0u8, 0u8)
        @Expect(redY, 76)
        @Expect(redCb, 85)
        @Expect(redCr, 255)
        let (blueY, blueCb, blueCr) = jpegRgbToYCbCr(0u8, 0u8, 255u8)
        @Expect(blueY, 29)
        @Expect(blueCb, 255)
        @Expect(blueCr, 107)
        let encoder = JpegEncoder()
        let block = Array<Int64>(64, repeat: 0)
        block[0] = 8 * Int64(encoder.quant[0][0]) * 5
        block[JPEG_UNZIG[1]] = 8 * Int64(encoder.quant[0][1]) * 300
        block[JPEG_UNZIG[21]] = 8 * Int64(encoder.quant[0][21]) * 3
        let dc = encoder.emitBlockCoefficients(block, 0, 0)
        @Expect(dc, 5)
        @Expect(encoder.out.size > 0, true)
        let zero = Faker(9408).imageJpeg(0, 0)
        @Expect(zero.size, 591)
        @Expect(Int64(zero[0]), 255)
        @Expect(Int64(zero[1]), 216)
        @Expect(Int64(zero[zero.size - 2]), 255)
        @Expect(Int64(zero[zero.size - 1]), 217)
        let oversized = Faker(9409).imageJpeg(65536, 1)
        @Expect(oversized.size, 0)
    }

    @TestCase
    func testPngStructureAndPixels(): Unit {
        let sizes: Array<(Int64, Int64)> = [(1, 1), (2, 3), (10, 10), (17, 13), (150, 150)]
        for (item in sizes) {
            let image = testImagePattern(item[0], item[1])
            let data = pngEncode(image)
            testCheckPng(data, image)
        }
        let generated = Faker(9410).imagePng(8, 6)
        let image = Faker(9410).image(8, 6)
        @Expect(Int64(generated[0]), 137)
        @Expect(Int64(generated[1]), 80)
        testCheckPng(generated, image)
        let zero = Faker(9411).imagePng(0, 0)
        @Expect(zero.size, 0)
        let zeroHeight = Faker(9411).imagePng(3, 0)
        @Expect(zeroHeight.size, 0)
        let p1 = Faker(9412).imagePng(12, 9)
        let p2 = Faker(9412).imagePng(12, 9)
        @Expect(p1.size, p2.size)
        @Expect(testByteChecksum(p1), testByteChecksum(p2))
        let p3 = Faker(9413).imagePng(12, 9)
        @Expect(testByteChecksum(p1) != testByteChecksum(p3), true)
    }

    @TestCase
    func testImageLookupAndTemplate(): Unit {
        let f = Faker(9414)
        let jpegInfo = testInfoOf(getFuncLookup("imagejpeg"))
        @Expect(jpegInfo.display, "Image JPEG")
        @Expect(jpegInfo.category, "image")
        @Expect(jpegInfo.output, "[]byte")
        @Expect(jpegInfo.contentType, "image/jpeg")
        @Expect(jpegInfo.params.size, 2)
        @Expect(jpegInfo.params[0].field, "width")
        @Expect(jpegInfo.params[0].defaultValue, "500")
        @Expect(jpegInfo.params[1].field, "height")
        @Expect(jpegInfo.params[1].defaultValue, "500")
        let pngInfo = testInfoOf(getFuncLookup("imagepng"))
        @Expect(pngInfo.display, "Image PNG")
        @Expect(pngInfo.output, "[]byte")
        @Expect(pngInfo.contentType, "image/png")
        let params = newMapParams()
        params.add("width", "12")
        params.add("height", "10")
        let jpegBytes = fakeAnyAs<Array<Byte>>(callLookupGenerate(f, jpegInfo, params))
        @Expect(Int64(jpegBytes[0]), 255)
        @Expect(Int64(jpegBytes[1]), 216)
        @Expect(Int64(jpegBytes[jpegBytes.size - 2]), 255)
        @Expect(Int64(jpegBytes[jpegBytes.size - 1]), 217)
        let f2 = Faker(9414)
        let refParams = newMapParams()
        refParams.add("width", "12")
        refParams.add("height", "10")
        let direct = f2.imageJpeg(12, 10)
        let lookedUp = fakeAnyAs<Array<Byte>>(callLookupGenerate(Faker(9414), jpegInfo, refParams))
        @Expect(lookedUp.size, direct.size)
        @Expect(testByteChecksum(lookedUp), testByteChecksum(direct))
        let pngParams = newMapParams()
        pngParams.add("width", "11")
        pngParams.add("height", "10")
        let pngBytes = fakeAnyAs<Array<Byte>>(callLookupGenerate(f, pngInfo, pngParams))
        @Expect(Int64(pngBytes[0]), 137)
        @Expect(Int64(pngBytes[1]), 80)
        @Expect(Int64(pngBytes[2]), 78)
        @Expect(Int64(pngBytes[3]), 71)
        let errorCases: Array<(String, String, String)> = [
            ("width", "9", "invalid image width, must be greater than 10, less than 1000"),
            ("width", "1000", "invalid image width, must be greater than 10, less than 1000"),
            ("height", "9", "invalid image height, must be greater than 10, less than 1000"),
            ("height", "1000", "invalid image height, must be greater than 10, less than 1000")
        ]
        for (item in errorCases) {
            let bad = newMapParams()
            if (item[0] == "width") {
                bad.add("width", item[1])
                bad.add("height", "10")
            } else {
                bad.add("width", "10")
                bad.add("height", item[1])
            }
            var jpegMessage = ""
            try {
                let _ = callLookupGenerate(f, jpegInfo, bad)
            } catch (e: IllegalArgumentException) {
                jpegMessage = e.message
            }
            @Expect(jpegMessage, item[2])
            var pngMessage = ""
            try {
                let _ = callLookupGenerate(f, pngInfo, bad)
            } catch (e: IllegalArgumentException) {
                pngMessage = e.message
            }
            @Expect(pngMessage, item[2])
        }
        let expectedImage = Faker(9415).image(1, 1).toString()
        @Expect(Faker(9415).template("{{Image 1 1}}"), expectedImage)
        let jpegText = Faker(9416).template("{{ImageJpeg 1 1}}")
        @Assert(jpegText.startsWith("[255 216 255 219 "))
        @Assert(jpegText.endsWith(" 255 217]"))
        let pngText = Faker(9417).template("{{ImagePng 1 1}}")
        @Assert(pngText.startsWith("[137 80 78 71 13 10 26 10 "))
        @Assert(pngText.endsWith(" 174 66 96 130]"))
        @Expect(Faker(9418).template("{{Image 0 0}}"), "&{[] 0 (0,0)-(0,0)}")
        let templates = ["{{Image 1}}", "{{ImageJpeg 1}}", "{{ImagePng 1}}"]
        for (source in templates) {
            let message = testImageTemplateError(Faker(9419), source)
            @Expect(message.contains("wrong number of args"), true)
        }
        let badType = testImageTemplateError(Faker(9420), "{{ImageJpeg \"x\" 2}}")
        @Expect(badType.contains("expected int"), true)
        @Expect(testImageTemplateError(Faker(9422), "{{Image 1 1}}"), "")
        @Expect(testImageTemplateError(Faker(9423), "plain"), "")
    }
}

func testImageTemplateError(f: Faker, source: String): String {
    try {
        let _ = f.template(source)
    } catch (e: IllegalArgumentException) {
        return e.message
    }
    return ""
}

