# gofakeit4cj API 索引

> 本文件由 `scripts/gen_api_doc.py` 自动生成，列出 `src/` 中全部 `public` 类型与函数签名。
> 语义与上游 gofakeit 的逐函数对应关系见 [upstream-parity.md](upstream-parity.md)。

- 公开类型：**34** 个（含 `Faker` 类本体）；公开函数/构造/重载签名：**499** 个


## address.cj — 地址

<details open>
<summary>address.cj 公开函数（15）</summary>

- `city(): String`
- `state(): String`
- `stateAbbrev(): String`
- `streetPrefix(): String`
- `streetSuffix(): String`
- `streetName(): String`
- `streetNumber(): String`
- `street(): String`
- `zip(): String`
- `country(): String`
- `countryCode(): String`
- `address(): String`
- `latitude(): Float64`
- `longitude(): Float64`
- `timezone(): String`

</details>

## business.cj — 商业（公司、商品）

<details open>
<summary>business.cj 公开函数（7）</summary>

- `companySuffix(): String`
- `company(): String`
- `productAdjective(): String`
- `productNoun(): String`
- `productName(): String`
- `productCategory(): String`
- `productPrice(): Float64`

</details>

## color.cj — 颜色

<details open>
<summary>color.cj 公开函数（5）</summary>

- `color(): String`
- `safeColor(): String`
- `hexColor(): String`
- `rgbColor(): Array<Int64>`
- `rgbColorString(): String`

</details>

## credit_card_options.cj — credit_card_options.cj

类型：`class CreditCardOptions`

<details open>
<summary>credit_card_options.cj 公开函数（1）</summary>

- `init(types!: Array<String> = Array<String>(), bins!: Array<String> = Array<String>(), gaps!: Bool = false)`

</details>

## csv.cj — CSV 生成器

<details open>
<summary>csv.cj 公开函数（1）</summary>

- `csv(options!: ?CSVOptions = None): String`

</details>

## datetime.cj — 日期时间

<details open>
<summary>datetime.cj 公开函数（14）</summary>

- `date(): String`
- `dateRange(start: String, end: String): String`
- `dateTime(): String`
- `timeString(): String`
- `year(): Int64`
- `month(): Int64`
- `monthString(): String`
- `day(): Int64`
- `weekday(): String`
- `hour(): Int64`
- `minute(): Int64`
- `second(): Int64`
- `unixTime(): Int64`
- `nanosecond(): Int64`

</details>

## email_text.cj — 邮件文本生成器（Faker.emailText）

<details open>
<summary>email_text.cj 公开函数（1）</summary>

- `emailText(options!: ?EmailOptions = None): String`

</details>

## faker.cj — 核心随机源与数值原语

类型：`class Faker`

<details open>
<summary>faker.cj 公开函数（12）</summary>

- `init()`
- `init(seed: UInt64)`
- `seedValue(): UInt64`
- `bool(): Bool`
- `int64(): Int64`
- `uint64(): UInt64`
- `int64Below(max: Int64): Int64`
- `number(min: Int64, max: Int64): Int64`
- `numberOrMin(min: Int64, max: Int64): Int64`
- `float64(): Float64`
- `float64Range(min: Float64, max: Float64): Float64`
- `float64Below(max: Float64): Float64`

</details>

## finance.cj — 金融（货币、信用卡、条形码）

<details open>
<summary>finance.cj 公开函数（8）</summary>

- `currencyShort(): String`
- `currencyLong(): String`
- `creditCardType(): String`
- `creditCardNumber(): String`
- `creditCardNumber(options: CreditCardOptions): String`
- `creditCardCvv(): String`
- `creditCardExp(): String`
- `barcode(): String`

</details>

## fixed_width.cj — FixedWidth 表格生成器

<details open>
<summary>fixed_width.cj 公开函数（1）</summary>

- `fixedWidth(options!: ?FixedWidthOptions = None): String`

</details>

## format_options.cj — 格式生成器选项（CSV/JSON/XML/SQL/FixedWidth）

类型：`class CSVOptions`、`class JSONOptions`、`class XMLOptions`、`class SQLOptions`、`class FixedWidthOptions`

<details open>
<summary>format_options.cj 公开函数（5）</summary>

- `init(delimiter!: String = "", rowCount!: Int64 = 0, fields!: Array<Field> = Array<Field>())`
- `init(jsonType!: String = "", rowCount!: Int64 = 0, indent!: Bool = false, fields!: Array<Field> = Array<Field>())`
- `init(xmlType!: String = "", rootElement!: String = "", recordElement!: String = "", rowCount!: Int64 = 0, indent!: Bool = false, fields!: Array<Field> = Array<Field>())`
- `init(table!: String = "", count!: Int64 = 0, fields!: Array<Field> = Array<Field>())`
- `init(rowCount!: Int64 = 0, fields!: Array<Field> = Array<Field>())`

</details>

## internet.cj — 互联网

<details open>
<summary>internet.cj 公开函数（15）</summary>

- `domainSuffix(): String`
- `domainName(): String`
- `username(): String`
- `email(): String`
- `safeEmail(): String`
- `freeEmail(): String`
- `url(): String`
- `ipv4Address(): String`
- `ipv6Address(): String`
- `macAddress(): String`
- `password(length!: Int64 = 14): String`
- `userAgent(): String`
- `httpStatusCode(): String`
- `httpMethod(): String`
- `imageUrl(width!: Int64 = 640, height!: Int64 = 480): String`

</details>

## isbn_options.cj — ISBN 选项（ProductISBN 参数）

类型：`class ISBNOptions`

<details open>
<summary>isbn_options.cj 公开函数（1）</summary>

- `init(version!: String = "13", separator!: String = "-")`

</details>

## json.cj — JSON 生成器

<details open>
<summary>json.cj 公开函数（1）</summary>

- `json(options!: ?JSONOptions = None): String`

</details>

## lookup.cj — lookup 注册表与 Info/Param/MapParams/Field

类型：`class Param`、`class MapParams`、`class Info`、`class Field`

<details open>
<summary>lookup.cj 公开函数（12）</summary>

- `init(field!: String = "", display!: String = "", paramType!: String = "", optional!: Bool = false, defaultValue!: String = "", options!: Array<String> = Array<String>(), description!: String = "")`
- `init()`
- `add(field: String, value: String): Unit`
- `get(field: String): Array<String>`
- `size(): Int64`
- `init(display!: String = "", category!: String = "", description!: String = "", example!: String = "", output!: String = "", aliases!: Array<String> = Array<String>(), keywords!: Array<String> = Array<String>(), contentType!: String = "", params!: Array<Param> = Array<Param>(), generate!: ?GenerateFunc = None)`
- `init(name!: String = "", function!: String = "", params!: ?MapParams = None)`
- `newMapParams(): MapParams`
- `addFuncLookup(functionName: String, info: Info): Unit`
- `getFuncLookup(functionName: String): ?Info`
- `removeFuncLookup(functionName: String): Unit`
- `getRandomSimpleFunc(f: Faker): (String, Info)`

</details>

## lookup_getters.cj — Info 参数读取器（Get* 对应）

<details open>
<summary>lookup_getters.cj 公开函数（12）</summary>

- `getField(m: ?MapParams, field: String): (Param, Array<String>)`
- `getString(m: ?MapParams, field: String): String`
- `getStringArray(m: ?MapParams, field: String): Array<String>`
- `getAny(m: ?MapParams, field: String): Any`
- `getBool(m: ?MapParams, field: String): Bool`
- `getInt(m: ?MapParams, field: String): Int64`
- `getUint(m: ?MapParams, field: String): Int64`
- `getFloat64(m: ?MapParams, field: String): Float64`
- `getFloat32(m: ?MapParams, field: String): Float32`
- `getIntArray(m: ?MapParams, field: String): Array<Int64>`
- `getUintArray(m: ?MapParams, field: String): Array<Int64>`
- `getFloat32Array(m: ?MapParams, field: String): Array<Float32>`

</details>

## lorem.cj — Lorem 文本、名言与问题

<details open>
<summary>lorem.cj 公开函数（5）</summary>

- `word(): String`
- `sentence(wordCount!: Int64 = 8): String`
- `paragraph(paragraphCount!: Int64 = 3, sentenceCount!: Int64 = 4, wordCount!: Int64 = 8): String`
- `question(): String`
- `quoteText(): String`

</details>

## map.cj — 随机 Map 生成

<details open>
<summary>map.cj 公开函数（1）</summary>

- `map(): HashMap<String, Any>`

</details>

## markdown.cj — Markdown 文档生成器

<details open>
<summary>markdown.cj 公开函数（1）</summary>

- `markdown(options!: ?MarkdownOptions = None): String`

</details>

## person.cj — 人物

<details open>
<summary>person.cj 公开函数（14）</summary>

- `firstNameMale(): String`
- `firstNameFemale(): String`
- `firstName(): String`
- `lastName(): String`
- `nameMale(): String`
- `nameFemale(): String`
- `name(): String`
- `namePrefix(): String`
- `nameSuffix(): String`
- `jobDescriptor(): String`
- `jobLevel(): String`
- `jobTitle(): String`
- `job(): String`
- `hobby(): String`

</details>

## phone.cj — 电话

<details open>
<summary>phone.cj 公开函数（7）</summary>

- `areaCode(): String`
- `exchangeCode(): String`
- `lineNumber(): String`
- `phone(): String`
- `phoneFormatted(): String`
- `tollFreePhone(): String`
- `e164Phone(): String`

</details>

## regex.cj — RE2 子集正则解析与随机生成

<details open>
<summary>regex.cj 公开函数（1）</summary>

- `regex(pattern: String): String`

</details>

## rgba_image.cj — 随机 RGBA 图像（Faker.image / imageJpeg / imagePng）

类型：`class RGBAImage`

<details open>
<summary>rgba_image.cj 公开函数（6）</summary>

- `rgbaAt(x: Int64, y: Int64): (Byte, Byte, Byte, Byte)`
- `setRGBA(x: Int64, y: Int64, r: Byte, g: Byte, b: Byte, a: Byte): Unit`
- `toString(): String`
- `image(width: Int64, height: Int64): RGBAImage`
- `imageJpeg(width: Int64, height: Int64): Array<Byte>`
- `imagePng(width: Int64, height: Int64): Array<Byte>`

</details>

## sql.cj — SQL 生成器

<details open>
<summary>sql.cj 公开函数（1）</summary>

- `sql(options: SQLOptions): String`

</details>

## string.cj — 字符串、模式替换与 UUID

<details open>
<summary>string.cj 公开函数（13）</summary>

- `letter(): String`
- `letterN(count: Int64): String`
- `letterCase(upper: Bool): String`
- `randomString(length: Int64): String`
- `randomString(list: Array<String>): String`
- `randomStringFrom(chars: Array<String>, length: Int64): String`
- `lexify(pattern: String): String`
- `numerify(pattern: String): String`
- `bothify(pattern: String): String`
- `shuffleString(value: String): String`
- `hexDigit(): String`
- `uuid(): String`
- `capitalize(value: String): String`

</details>

## struct_fake.cj — 结构化填充与 @FakeFill 运行时（Fakeable / FakeFillable / 注解 / 辅助函数）

类型：`class FakeField`、`class FakeSize`、`class FakeFormat`、`interface Fakeable`、`interface FakeFillable`

<details open>
<summary>struct_fake.cj 公开函数（40）</summary>

- `fakeAnyAs<T>(value: Any): T`
- `fakeLookupValueAs<T>(faker: Faker, tag: String): T`
- `fakeTagString(faker: Faker, tag: String): String`
- `fakeTagInt8(faker: Faker, tag: String): Int8`
- `fakeTagInt16(faker: Faker, tag: String): Int16`
- `fakeTagInt32(faker: Faker, tag: String): Int32`
- `fakeTagInt64(faker: Faker, tag: String): Int64`
- `fakeTagUInt8(faker: Faker, tag: String): UInt8`
- `fakeTagUInt16(faker: Faker, tag: String): UInt16`
- `fakeTagUInt32(faker: Faker, tag: String): UInt32`
- `fakeTagUInt64(faker: Faker, tag: String): UInt64`
- `fakeTagFloat32(faker: Faker, tag: String): Float32`
- `fakeTagFloat64(faker: Faker, tag: String): Float64`
- `fakeTagBool(faker: Faker, tag: String): Bool`
- `fakeTagDateTime(faker: Faker, tag: String, format: String): DateTime`
- `fakeParseSize(faker: Faker, tag: String): Int64`
- `fakeSizeFromTag(faker: Faker, tag: String, currentSize: Int64): Int64`
- `fakeMapSizeFromTag(faker: Faker, tag: String): Int64`
- `fakeBuildArray<T>(count: Int64, factory: () -> T): Array<T>`
- `fakeBuildList<T>(count: Int64, factory: () -> T): ArrayList<T>`
- `fakeBuildMap<K, V>(count: Int64, keyFactory: () -> K, valueFactory: () -> V): HashMap<K, V> where K <: Hashable & Equatable<K>`
- `fakeFillValue<T>(faker: Faker, value: T, depth: Int64): T`
- `fakeFillOptionalValue<T>(faker: Faker, current: ?T, factory: () -> T, depth: Int64): ?T`
- `fakeTaggedValue<T>(faker: Faker, current: T, tag: String, depth: Int64): T`
- `fakeFillOptionalTaggedValue<T>(faker: Faker, current: ?T, tag: String, depth: Int64): ?T`
- `structFill<T>(target: T): T`
- `sliceFill(values: Array<String>): Array<String>`
- `sliceFill(values: Array<Int8>): Array<Int8>`
- `sliceFill(values: Array<Int16>): Array<Int16>`
- `sliceFill(values: Array<Int32>): Array<Int32>`
- `sliceFill(values: Array<Int64>): Array<Int64>`
- `sliceFill(values: Array<UInt8>): Array<UInt8>`
- `sliceFill(values: Array<UInt16>): Array<UInt16>`
- `sliceFill(values: Array<UInt32>): Array<UInt32>`
- `sliceFill(values: Array<UInt64>): Array<UInt64>`
- `sliceFill(values: Array<Float32>): Array<Float32>`
- `sliceFill(values: Array<Float64>): Array<Float64>`
- `sliceFill(values: Array<Bool>): Array<Bool>`
- `sliceFill(values: Array<DateTime>): Array<DateTime>`
- `sliceFill<T>(values: Array<T>, factory: (Faker) -> T): Array<T>`

</details>

## svg_options.cj — svg_options.cj

类型：`class SVGOptions`

<details open>
<summary>svg_options.cj 公开函数（1）</summary>

- `init(width!: Int64 = 0, height!: Int64 = 0, svgType!: String = "", colors!: Array<String> = Array<String>())`

</details>

## template_engine.cj — Go text/template 子集解析与求值（Faker.template）

<details open>
<summary>template_engine.cj 公开函数（1）</summary>

- `template(template: String, options!: ?TemplateOptions = None): String`

</details>

## template_options.cj — Go 模板选项（TemplateOptions / MarkdownOptions / TemplateFunc）

类型：`class TemplateOptions`、`class MarkdownOptions`、`class EmailOptions`

<details open>
<summary>template_options.cj 公开函数（3）</summary>

- `init(funcs!: HashMap<String, TemplateFunc> = HashMap<String, TemplateFunc>(), data!: Any = ())`
- `init()`
- `init()`

</details>

## upstream_extra.cj — 补充上游函数（泛型洗牌 / map 采样 / 分类索引 / 队伍均分 / ISBN）

<details open>
<summary>upstream_extra.cj 公开函数（11）</summary>

- `shuffleAnySlice<T>(values: Array<T>): Array<T>`
- `randomMapKey<K, V>(map: HashMap<K, V>): ?K where K <: Hashable & Equatable<K> & Comparable<K>`
- `categories(): HashMap<String, Array<String>>`
- `teams(people: Array<String>, teamNames: Array<String>): HashMap<String, Array<String>>`
- `pastDate(): DateTime`
- `futureDate(): DateTime`
- `svg(options!: ?SVGOptions = None): String`
- `bitcoinAddress(): String`
- `bitcoinPrivateKey(): String`
- `nanoAddress(): String`
- `productISBN(options!: ?ISBNOptions = None): String`

</details>

## upstream_more.cj — 上游扩展方法（数值 / 平台 / UA / 游戏 / 语言 / 短语等）

<details open>
<summary>upstream_more.cj 公开函数（65）</summary>

- `unit(): String`
- `latitudeInRange(min: Float64, max: Float64): Float64`
- `longitudeInRange(min: Float64, max: Float64): Float64`
- `airlineFlightNumber(): String`
- `airlineRecordLocator(): String`
- `airlineSeat(): String`
- `beerAlcohol(): String`
- `beerIbu(): String`
- `beerBlg(): String`
- `niceColors(): Array<String>`
- `hslColor(): Array<Int64>`
- `timeZoneOffset(): Float64`
- `breakfast(): String`
- `lunch(): String`
- `dinner(): String`
- `drink(): String`
- `snack(): String`
- `dessert(): String`
- `urlSlug(words!: Int64 = 3): String`
- `httpStatusCodeSimple(): Int64`
- `logLevel(logType: String): String`
- `chromeUserAgent(): String`
- `firefoxUserAgent(): String`
- `safariUserAgent(): String`
- `operaUserAgent(): String`
- `flipACoin(): String`
- `uint(): UInt64`
- `uintN(n: UInt64): UInt64`
- `uint8(): UInt8`
- `uint16(): UInt16`
- `uint32(): UInt32`
- `uintRange(min: UInt64, max: UInt64): UInt64`
- `int(): Int64`
- `intN(n: Int64): Int64`
- `int8(): Int8`
- `int16(): Int16`
- `int32(): Int32`
- `intRange(min: Int64, max: Int64): Int64`
- `float32(): Float32`
- `float32Range(min: Float32, max: Float32): Float32`
- `shuffleInts(a: Array<Int64>): Unit`
- `randomInt(i: Array<Int64>): Int64`
- `randomUint(u: Array<UInt64>): UInt64`
- `hexUint(bitSize: Int64): String`
- `digit(): String`
- `digitN(n: Int64): String`
- `vowel(): String`
- `shuffleStrings(a: Array<String>): Unit`
- `id(): String`
- `gamertag(): String`
- `dice(numDice: Int64, sides: Array<Int64>): Array<Int64>`
- `adjective(): String`
- `adverb(): String`
- `connective(): String`
- `noun(): String`
- `nounProper(): String`
- `preposition(): String`
- `pronoun(): String`
- `verb(): String`
- `loremIpsumSentence(wordCount: Int64): String`
- `loremIpsumParagraph(paragraphCount: Int64, sentenceCount: Int64, wordCount: Int64, separator: String): String`
- `phraseNoun(): String`
- `phraseAdverb(): String`
- `phrasePreposition(): String`
- `phraseVerb(): String`

</details>

## upstream_pick.cj — 上游词表 pick 方法（脚本生成，156 个）

<details open>
<summary>upstream_pick.cj 公开函数（156）</summary>

- `countryAbr(): String`
- `airlineAircraftType(): String`
- `airlineAirplane(): String`
- `airlineAirport(): String`
- `airlineAirportIATA(): String`
- `petName(): String`
- `animal(): String`
- `animalType(): String`
- `farmAnimal(): String`
- `cat(): String`
- `dog(): String`
- `bird(): String`
- `beerName(): String`
- `beerStyle(): String`
- `beerHop(): String`
- `beerYeast(): String`
- `beerMalt(): String`
- `bookTitle(): String`
- `bookAuthor(): String`
- `bookGenre(): String`
- `carType(): String`
- `carFuelType(): String`
- `carTransmissionType(): String`
- `carMaker(): String`
- `carModel(): String`
- `celebrityActor(): String`
- `celebrityBusiness(): String`
- `celebritySport(): String`
- `blurb(): String`
- `buzzWord(): String`
- `bS(): String`
- `timeZoneFull(): String`
- `timeZoneRegion(): String`
- `timeZoneAbv(): String`
- `emojiCategory(): String`
- `emojiAlias(): String`
- `emojiTag(): String`
- `emojiFlag(): String`
- `emojiAnimal(): String`
- `emojiFood(): String`
- `emojiPlant(): String`
- `emojiMusic(): String`
- `emojiVehicle(): String`
- `emojiSport(): String`
- `emojiFace(): String`
- `emojiHand(): String`
- `emojiClothing(): String`
- `emojiLandmark(): String`
- `emojiElectronics(): String`
- `emojiGame(): String`
- `emojiTools(): String`
- `emojiWeather(): String`
- `emojiJob(): String`
- `emojiPerson(): String`
- `emojiGesture(): String`
- `emojiCostume(): String`
- `fileExtension(): String`
- `fileMimeType(): String`
- `fruit(): String`
- `vegetable(): String`
- `hackerAbbreviation(): String`
- `hackerAdjective(): String`
- `hackerNoun(): String`
- `hackerVerb(): String`
- `hackeringVerb(): String`
- `hipsterWord(): String`
- `inputName(): String`
- `httpVersion(): String`
- `language(): String`
- `languageAbbreviation(): String`
- `languageBCP(): String`
- `programmingLanguage(): String`
- `minecraftOre(): String`
- `minecraftWood(): String`
- `minecraftArmorTier(): String`
- `minecraftArmorPart(): String`
- `minecraftWeapon(): String`
- `minecraftTool(): String`
- `minecraftDye(): String`
- `minecraftFood(): String`
- `minecraftAnimal(): String`
- `minecraftVillagerJob(): String`
- `minecraftVillagerStation(): String`
- `minecraftVillagerLevel(): String`
- `minecraftMobPassive(): String`
- `minecraftMobNeutral(): String`
- `minecraftMobHostile(): String`
- `minecraftMobBoss(): String`
- `minecraftBiome(): String`
- `minecraftWeather(): String`
- `movieName(): String`
- `movieGenre(): String`
- `bankName(): String`
- `bankType(): String`
- `middleName(): String`
- `ethnicity(): String`
- `productFeature(): String`
- `productMaterial(): String`
- `productDimension(): String`
- `productUseCase(): String`
- `productBenefit(): String`
- `productSuffix(): String`
- `songName(): String`
- `songArtist(): String`
- `songGenre(): String`
- `albumName(): String`
- `albumGenre(): String`
- `albumLabel(): String`
- `phrase(): String`
- `adjectiveDescriptive(): String`
- `adjectiveQuantitative(): String`
- `adjectiveProper(): String`
- `adjectiveDemonstrative(): String`
- `adjectivePossessive(): String`
- `adjectiveInterrogative(): String`
- `adjectiveIndefinite(): String`
- `adverbManner(): String`
- `adverbDegree(): String`
- `adverbPlace(): String`
- `adverbTimeDefinite(): String`
- `adverbTimeIndefinite(): String`
- `adverbFrequencyDefinite(): String`
- `adverbFrequencyIndefinite(): String`
- `connectiveTime(): String`
- `connectiveComparative(): String`
- `connectiveComplaint(): String`
- `connectiveListing(): String`
- `connectiveCasual(): String`
- `connectiveExamplify(): String`
- `interjection(): String`
- `loremIpsumWord(): String`
- `nounCommon(): String`
- `nounConcrete(): String`
- `nounAbstract(): String`
- `nounCollectivePeople(): String`
- `nounCollectiveAnimal(): String`
- `nounCollectiveThing(): String`
- `nounCountable(): String`
- `nounUncountable(): String`
- `nounDeterminer(): String`
- `prepositionSimple(): String`
- `prepositionDouble(): String`
- `prepositionCompound(): String`
- `pronounPersonal(): String`
- `pronounObject(): String`
- `pronounPossessive(): String`
- `pronounReflective(): String`
- `pronounIndefinite(): String`
- `pronounDemonstrative(): String`
- `pronounInterrogative(): String`
- `pronounRelative(): String`
- `verbAction(): String`
- `verbTransitive(): String`
- `verbIntransitive(): String`
- `verbLinking(): String`
- `verbHelping(): String`

</details>

## upstream_structs.cj — 结构体数据类（*Info）与工厂方法

类型：`class AddressInfo`、`class JobInfo`、`class CreditCardInfo`、`class ContactInfo`、`class PersonInfo`、`class BookInfo`、`class CarInfo`、`class MovieInfo`、`class SongInfo`、`class AlbumInfo`、`class CurrencyInfo`、`class ProductInfo`

<details open>
<summary>upstream_structs.cj 公开函数（25）</summary>

- `init(address: String, street: String, unit: String, city: String, state: String, zip: String, country: String, latitude: Float64, longitude: Float64)`
- `init(company: String, title: String, descriptor: String, level: String)`
- `init(cardType: String, number: String, exp: String, cvv: String)`
- `init(phone: String, email: String)`
- `init(firstName: String, lastName: String, gender: String, age: Int64, ssn: String, hobby: String, job: JobInfo, address: AddressInfo, contact: ContactInfo, creditCard: CreditCardInfo)`
- `init(title: String, author: String, genre: String)`
- `init(carType: String, fuel: String, transmission: String, brand: String, model: String, year: Int64)`
- `init(name: String, genre: String)`
- `init(name: String, artist: String, genre: String)`
- `init(name: String, genre: String, label: String)`
- `init(short: String, long: String)`
- `init(name: String, description: String, categories: Array<String>, price: Float64, features: Array<String>, color: String, material: String, upc: String, audience: Array<String>, dimension: String, useCase: String, benefit: String, suffix: String)`
- `addressInfo(): AddressInfo`
- `jobInfo(): JobInfo`
- `creditCard(): CreditCardInfo`
- `contact(): ContactInfo`
- `person(): PersonInfo`
- `book(): BookInfo`
- `car(): CarInfo`
- `movie(): MovieInfo`
- `song(): SongInfo`
- `album(): AlbumInfo`
- `currency(): CurrencyInfo`
- `product(): ProductInfo`
- `school(): String`

</details>

## upstream_template.cj — 模板引擎（generate lookup）与文本 / 错误 / 产品 / 支付 / 加权采样

<details open>
<summary>upstream_template.cj 公开函数（36）</summary>

- `generate(dataVal: String): String`
- `emoji(): String`
- `emojiSentence(): String`
- `error(): String`
- `errorObject(): String`
- `errorDatabase(): String`
- `errorGRPC(): String`
- `errorHTTP(): String`
- `errorHTTPClient(): String`
- `errorHTTPServer(): String`
- `errorRuntime(): String`
- `errorValidation(): String`
- `hackerPhrase(): String`
- `hipsterSentence(): String`
- `hipsterParagraph(): String`
- `slogan(): String`
- `comment(): String`
- `apiUserAgent(): String`
- `productAudience(): Array<String>`
- `productDescription(): String`
- `productUPC(): String`
- `appName(): String`
- `appVersion(): String`
- `appAuthor(): String`
- `age(): Int64`
- `ssn(): String`
- `ein(): String`
- `gender(): String`
- `socialMedia(): String`
- `bio(): String`
- `price(min: Float64, max: Float64): Float64`
- `achRouting(): String`
- `achAccount(): String`
- `cusip(): String`
- `isin(): String`
- `weighted<T>(options: Array<T>, weights: Array<Float64>): T`

</details>

## xml.cj — XML 生成器

<details open>
<summary>xml.cj 公开函数（1）</summary>

- `xml(options!: ?XMLOptions = None): String`

</details>

