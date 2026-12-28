package gofakeit4cj

// Upstream image.go: random RGBA images plus JPEG and PNG encoding.
// Upstream: brianvoe/gofakeit (MIT License; see NOTICE).
//
// The JPEG encoder in jpeg_encoder.cj follows Go's image/jpeg baseline writer
// and its IJG-derived integer DCT; see NOTICE.

/// A random opaque RGBA image returned by [Faker.image].
///
/// The fields mirror the parts of Go's `image.RGBA` that callers use: pixel
/// buffer in RGBA order, row stride in bytes, and image dimensions. The image
/// is always opaque (alpha is 255 for every pixel), like upstream `Image`.
public class RGBAImage <: ToString {
    /// Image width in pixels.
    public let width: Int64
    /// Image height in pixels.
    public let height: Int64
    /// Number of bytes between the start of consecutive rows (width * 4).
    public let stride: Int64
    /// Pixel buffer in R, G, B, A order, row by row.
    public let pixels: Array<Byte>

    init(width: Int64, height: Int64, pixels: Array<Byte>) {
        this.width = width
        this.height = height
        this.stride = width * 4
        this.pixels = pixels
    }

    /// Returns the RGBA values at ([x], [y]); out-of-range coordinates return `(0, 0, 0, 0)`.
    public func rgbaAt(x: Int64, y: Int64): (Byte, Byte, Byte, Byte) {
        if (x < 0 || y < 0 || x >= width || y >= height) {
            return (0u8, 0u8, 0u8, 0u8)
        }
        let offset = y * stride + x * 4
        return (pixels[offset], pixels[offset + 1], pixels[offset + 2], pixels[offset + 3])
    }

    /// Sets the RGBA values at ([x], [y]); out-of-range coordinates are ignored (like Go `RGBA.SetRGBA`).
    public func setRGBA(x: Int64, y: Int64, r: Byte, g: Byte, b: Byte, a: Byte): Unit {
        if (x < 0 || y < 0 || x >= width || y >= height) {
            return
        }
        let offset = y * stride + x * 4
        pixels[offset] = r
        pixels[offset + 1] = g
        pixels[offset + 2] = b
        pixels[offset + 3] = a
    }

    /// Formats the image like Go's `fmt.Sprint` on `*image.RGBA`.
    public func toString(): String {
        let sb = StringBuilder()
        sb.append("&{[")
        for (i in 0..pixels.size) {
            if (i > 0) {
                sb.append(" ")
            }
            sb.append(pixels[i].toString())
        }
        sb.append("] ${stride} (0,0)-(${width},${height})}")
        return sb.toString()
    }
}

func imagePixelCountValid(width: Int64, height: Int64): Bool {
    if (width < 0 || height < 0) {
        return false
    }
    let maxPixels = Int64.Max / 4
    if (width > maxPixels) {
        return false
    }
    if (height == 0) {
        return true
    }
    return width <= maxPixels / height
}

extend Faker {
    /// Returns a random opaque RGBA image of [width] x [height] pixels.
    ///
    /// Pixels are generated in column-major order (x first, then y), matching
    /// upstream `Image`, so a seeded Faker produces the same pixels as Go.
    ///
    /// @throws IllegalArgumentException when [width] or [height] is negative or too large
    public func image(width: Int64, height: Int64): RGBAImage {
        if (!imagePixelCountValid(width, height)) {
            throw IllegalArgumentException("image: NewRGBA Rectangle has huge or negative dimensions")
        }
        let stride = width * 4
        let pixels = Array<Byte>(stride * height, repeat: 0u8)
        for (x in 0..width) {
            for (y in 0..height) {
                let offset = y * stride + x * 4
                pixels[offset] = UInt8(number(0, 255))
                pixels[offset + 1] = UInt8(number(0, 255))
                pixels[offset + 2] = UInt8(number(0, 255))
                pixels[offset + 3] = 0xFFu8
            }
        }
        return RGBAImage(width, height, pixels)
    }

    /// Returns a random RGBA image encoded as baseline JPEG bytes (quality 75, 4:2:0).
    ///
    /// The encoded bytes match Go's `image/jpeg.Encode(..., nil)` for the same
    /// pixels. When either dimension is 65536 or larger, an empty byte array is
    /// returned, matching Go's encoder error path that upstream ignores.
    ///
    /// @throws IllegalArgumentException when [width] or [height] is negative or too large
    public func imageJpeg(width: Int64, height: Int64): Array<Byte> {
        let img = image(width, height)
        if (width >= 65536 || height >= 65536) {
            return Array<Byte>()
        }
        return jpegEncode(img)
    }

    /// Returns a random RGBA image encoded as PNG bytes (8-bit truecolor, opaque).
    ///
    /// The rows use filter type 0 and the zlib stream uses stored deflate blocks,
    /// so the output is a valid PNG that decodes to the same pixels as the image,
    /// though the compressed bytes differ from Go's `image/png` output. When
    /// either dimension is 0, an empty byte array is returned (upstream ignores
    /// the encoder error for zero-sized images).
    ///
    /// @throws IllegalArgumentException when [width] or [height] is negative or too large
    public func imagePng(width: Int64, height: Int64): Array<Byte> {
        let img = image(width, height)
        if (width == 0 || height == 0) {
            return Array<Byte>()
        }
        return pngEncode(img)
    }
}
