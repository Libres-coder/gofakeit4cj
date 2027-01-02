package gofakeit4cj

// Parameterized Faker methods exposed as Go text/template functions. Zero-arg
// methods are generated into template_faker_funcs.cj.

/// Accepts no argument or a single `nil` options argument.
///
/// @throws IllegalArgumentException when extra or non-nil arguments are passed
func templateRequireNilOptions(name: String, args: Array<Any>): Unit {
    if (args.size == 0) {
        return
    }
    let isNil = templateIsNilValue(args[0])
    if (args.size == 1 && isNil) {
        return
    }
    throw IllegalArgumentException("template: wrong number of args for ${name}: want nil or no args")
}

/// Parameterized Faker methods (string and number helpers).
///
/// @throws IllegalArgumentException when the argument count or type is wrong
func templateFakerParamCall0(f: Faker, name: String, args: Array<Any>): ?Any {
    if (name == "Bothify") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.bothify(templateRequireString(args[0], name, 0)))
    }
    if (name == "Capitalize") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.capitalize(templateRequireString(args[0], name, 0)))
    }
    if (name == "Generate") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.generate(templateRequireString(args[0], name, 0)))
    }
    if (name == "Lexify") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.lexify(templateRequireString(args[0], name, 0)))
    }
    if (name == "Numerify") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.numerify(templateRequireString(args[0], name, 0)))
    }
    if (name == "Regex") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.regex(templateRequireString(args[0], name, 0)))
    }
    if (name == "ShuffleString") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.shuffleString(templateRequireString(args[0], name, 0)))
    }
    if (name == "LetterCase") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.letterCase(templateRequireBool(args[0], name)))
    }
    if (name == "LetterN") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.letterN(templateRequireInt(args[0], name)))
    }
    if (name == "DigitN") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.digitN(templateRequireInt(args[0], name)))
    }
    if (name == "LogLevel") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.logLevel(templateRequireString(args[0], name, 0)))
    }
    if (name == "RandomString") {
        templateRequireExactArgs(name, args, 1)
        match (args[0]) {
            case list: Array<String> => return Some(f.randomString(list))
            case _ => return Some(f.randomString(templateRequireInt(args[0], name)))
        }
    }
    if (name == "RandomStringFrom") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.randomStringFrom(templateRequireStringArray(args[0], name), templateRequireInt(args[1], name)))
    }
    if (name == "URLSlug") {
        if (args.size > 1) {
            throw IllegalArgumentException("template: wrong number of args for ${name}: want at most 1 got ${args.size}")
        }
        if (args.size == 0) {
            return Some(f.urlSlug())
        }
        return Some(f.urlSlug(words: templateRequireInt(args[0], name)))
    }
    if (name == "DateRange") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.dateRange(templateRequireString(args[0], name, 0), templateRequireString(args[1], name, 1)))
    }
    if (name == "Price") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.price(templateRequireFloat(args[0], name), templateRequireFloat(args[1], name)))
    }
    if (name == "Number") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.number(templateRequireInt(args[0], name), templateRequireInt(args[1], name)))
    }
    if (name == "NumberOrMin") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.numberOrMin(templateRequireInt(args[0], name), templateRequireInt(args[1], name)))
    }
    if (name == "IntN") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.intN(templateRequireInt(args[0], name)))
    }
    if (name == "Int64Below") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.int64Below(templateRequireInt(args[0], name)))
    }
    if (name == "UintN") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.uintN(templateRequireUInt(args[0], name)))
    }
    if (name == "UintRange") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.uintRange(templateRequireUInt(args[0], name), templateRequireUInt(args[1], name)))
    }
    if (name == "Float32Range") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.float32Range(Float32(templateRequireFloat(args[0], name)), Float32(templateRequireFloat(args[1], name))))
    }
    if (name == "Float64Range") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.float64Range(templateRequireFloat(args[0], name), templateRequireFloat(args[1], name)))
    }
    if (name == "Float64Below") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.float64Below(templateRequireFloat(args[0], name)))
    }
    if (name == "HexUint") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.hexUint(templateRequireInt(args[0], name)))
    }
    return None
}

/// Parameterized Faker methods (collections, text blocks, options and password).
///
/// @throws IllegalArgumentException when the argument count or type is wrong
func templateFakerParamCall1(f: Faker, name: String, args: Array<Any>): ?Any {
    if (name == "Dice") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.dice(templateRequireInt(args[0], name), templateRequireIntArray(args[1], name)))
    }
    if (name == "RandomInt") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.randomInt(templateRequireIntArray(args[0], name)))
    }
    if (name == "RandomUint") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.randomUint(templateRequireUIntArray(args[0], name)))
    }
    if (name == "Teams") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.teams(templateRequireStringArray(args[0], name), templateRequireStringArray(args[1], name)))
    }
    if (name == "Weighted") {
        templateRequireExactArgs(name, args, 2)
        let options = templateRequireArray(args[0], name)
        let weights = templateRequireFloatArray(args[1], name)
        return Some(f.weighted<Any>(options, weights))
    }
    if (name == "Password") {
        templateRequireExactArgs(name, args, 6)
        var flags = 0
        if (templateRequireBool(args[0], name)) {
            flags = flags | 1
        }
        if (templateRequireBool(args[1], name)) {
            flags = flags | 2
        }
        if (templateRequireBool(args[2], name)) {
            flags = flags | 4
        }
        if (templateRequireBool(args[3], name)) {
            flags = flags | 8
        }
        if (templateRequireBool(args[4], name)) {
            flags = flags | 16
        }
        return Some(passwordLookupGenerate(f, flags, templateRequireInt(args[5], name)))
    }
    if (name == "Paragraph") {
        if (args.size > 3) {
            throw IllegalArgumentException("template: wrong number of args for ${name}: want at most 3 got ${args.size}")
        }
        if (args.size == 0) {
            return Some(f.paragraph())
        }
        if (args.size == 1) {
            return Some(f.paragraph(paragraphCount: templateRequireInt(args[0], name)))
        }
        if (args.size == 2) {
            return Some(f.paragraph(paragraphCount: templateRequireInt(args[0], name), sentenceCount: templateRequireInt(args[1], name)))
        }
        return Some(f.paragraph(paragraphCount: templateRequireInt(args[0], name), sentenceCount: templateRequireInt(args[1], name), wordCount: templateRequireInt(args[2], name)))
    }
    if (name == "Sentence") {
        if (args.size > 1) {
            throw IllegalArgumentException("template: wrong number of args for ${name}: want at most 1 got ${args.size}")
        }
        if (args.size == 0) {
            return Some(f.sentence())
        }
        return Some(f.sentence(wordCount: templateRequireInt(args[0], name)))
    }
    if (name == "LoremIpsumSentence") {
        templateRequireExactArgs(name, args, 1)
        return Some(f.loremIpsumSentence(templateRequireInt(args[0], name)))
    }
    if (name == "LoremIpsumParagraph") {
        templateRequireExactArgs(name, args, 4)
        return Some(f.loremIpsumParagraph(templateRequireInt(args[0], name), templateRequireInt(args[1], name), templateRequireInt(args[2], name), templateRequireString(args[3], name, 3)))
    }
    if (name == "LatitudeInRange") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.latitudeInRange(templateRequireFloat(args[0], name), templateRequireFloat(args[1], name)))
    }
    if (name == "LongitudeInRange") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.longitudeInRange(templateRequireFloat(args[0], name), templateRequireFloat(args[1], name)))
    }
    if (name == "Image") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.image(templateRequireInt(args[0], name), templateRequireInt(args[1], name)))
    }
    if (name == "ImageJpeg") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.imageJpeg(templateRequireInt(args[0], name), templateRequireInt(args[1], name)))
    }
    if (name == "ImagePng") {
        templateRequireExactArgs(name, args, 2)
        return Some(f.imagePng(templateRequireInt(args[0], name), templateRequireInt(args[1], name)))
    }
    if (name == "ImageUrl" || name == "ImageURL") {
        if (args.size > 2) {
            throw IllegalArgumentException("template: wrong number of args for ${name}: want at most 2 got ${args.size}")
        }
        if (args.size == 0) {
            return Some(f.imageUrl())
        }
        if (args.size == 1) {
            return Some(f.imageUrl(width: templateRequireInt(args[0], name)))
        }
        return Some(f.imageUrl(width: templateRequireInt(args[0], name), height: templateRequireInt(args[1], name)))
    }
    return None
}

/// Parameterized Faker methods that take options (or nil) and CreditCardNumber.
///
/// @throws IllegalArgumentException when the argument count or type is wrong
func templateFakerParamCall2(f: Faker, name: String, args: Array<Any>): ?Any {
    if (name == "CSV") {
        templateRequireNilOptions(name, args)
        return Some(f.csv())
    }
    if (name == "JSON") {
        templateRequireNilOptions(name, args)
        return Some(f.json())
    }
    if (name == "XML") {
        templateRequireNilOptions(name, args)
        return Some(f.xml())
    }
    if (name == "FixedWidth") {
        templateRequireNilOptions(name, args)
        return Some(f.fixedWidth())
    }
    if (name == "Svg") {
        templateRequireNilOptions(name, args)
        return Some(f.svg())
    }
    if (name == "ProductISBN") {
        templateRequireNilOptions(name, args)
        return Some(f.productISBN())
    }
    if (name == "Markdown") {
        templateRequireNilOptions(name, args)
        return Some(f.markdown())
    }
    if (name == "EmailText") {
        templateRequireNilOptions(name, args)
        return Some(f.emailText())
    }
    if (name == "CreditCardNumber") {
        templateRequireNilOptions(name, args)
        return Some(f.creditCardNumber())
    }
    return None
}

/// Looks up a parameterized Faker method; returns None when [name] is not one.
///
/// @throws IllegalArgumentException when the argument count or type is wrong
func templateFakerParamCall(f: Faker, name: String, args: Array<Any>): ?Any {
    match (templateFakerParamCall0(f, name, args)) {
        case Some(value) => return Some(value)
        case None => ()
    }
    match (templateFakerParamCall1(f, name, args)) {
        case Some(value) => return Some(value)
        case None => ()
    }
    return templateFakerParamCall2(f, name, args)
}

/// Calls a Faker method exposed to templates; returns None when unknown.
///
/// @throws IllegalArgumentException when a known method receives wrong arguments
func templateCallFaker(f: Faker, name: String, args: Array<Any>): ?Any {
    match (templateFakerParamCall(f, name, args)) {
        case Some(value) => return Some(value)
        case None => ()
    }
    match (templateFakerZeroArgLookup(name)) {
        case Some(caller) =>
            if (args.size != 0) {
                throw IllegalArgumentException("template: wrong number of args for ${name}: want 0 got ${args.size}")
            }
            return Some(caller(f))
        case None => return None
    }
}
