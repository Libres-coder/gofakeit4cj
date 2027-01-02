# gofakeit 上游 API 对齐矩阵（upstream parity）

> 本文件由 `scripts/gen_parity.py` 生成，用来如实记录 gofakeit4cj 相对上游 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit) 的覆盖情况。

- 上游包级导出函数（不含测试文件）：**382** 个（另有同名 `*Faker` 方法镜像同一组能力）
- gofakeit4cj 公开方法总数：**455** 个（含仓颉侧新增的便利方法）

- **已对齐上游函数：382 / 382（100.0%）**；未转写 0 个

## 总览（按上游源文件）

| 上游文件 | 函数数 | 已对齐 | 未转写 |
|---|---:|---:|---:|
| `address.go` | 17 | 17 | 0 |
| `airline.go` | 7 | 7 | 0 |
| `animal.go` | 7 | 7 | 0 |
| `app.go` | 3 | 3 | 0 |
| `auth.go` | 2 | 2 | 0 |
| `beer.go` | 8 | 8 | 0 |
| `book.go` | 4 | 4 | 0 |
| `car.go` | 6 | 6 | 0 |
| `celebrity.go` | 3 | 3 | 0 |
| `color.go` | 6 | 6 | 0 |
| `company.go` | 10 | 10 | 0 |
| `csv.go` | 1 | 1 | 0 |
| `datetime.go` | 18 | 18 | 0 |
| `emoji.go` | 24 | 24 | 0 |
| `error.go` | 9 | 9 | 0 |
| `faker.go` | 3 | 3 | 0 |
| `file.go` | 2 | 2 | 0 |
| `finance.go` | 2 | 2 | 0 |
| `food.go` | 8 | 8 | 0 |
| `game.go` | 2 | 2 | 0 |
| `generate.go` | 4 | 4 | 0 |
| `hacker.go` | 6 | 6 | 0 |
| `hipster.go` | 3 | 3 | 0 |
| `html.go` | 2 | 2 | 0 |
| `id.go` | 2 | 2 | 0 |
| `image.go` | 3 | 3 | 0 |
| `internet.go` | 18 | 18 | 0 |
| `json.go` | 1 | 1 | 0 |
| `languages.go` | 4 | 4 | 0 |
| `lookup.go` | 5 | 5 | 0 |
| `minecraft.go` | 18 | 18 | 0 |
| `misc.go` | 5 | 5 | 0 |
| `movie.go` | 3 | 3 | 0 |
| `number.go` | 23 | 23 | 0 |
| `payment.go` | 16 | 16 | 0 |
| `person.go` | 20 | 20 | 0 |
| `product.go` | 13 | 13 | 0 |
| `school.go` | 1 | 1 | 0 |
| `slice.go` | 1 | 1 | 0 |
| `song.go` | 8 | 8 | 0 |
| `sql.go` | 1 | 1 | 0 |
| `string.go` | 9 | 9 | 0 |
| `struct.go` | 1 | 1 | 0 |
| `template.go` | 3 | 3 | 0 |
| `text.go` | 12 | 12 | 0 |
| `weighted.go` | 1 | 1 | 0 |
| `word_adjective.go` | 8 | 8 | 0 |
| `word_adverb.go` | 8 | 8 | 0 |
| `word_connective.go` | 7 | 7 | 0 |
| `word_general.go` | 1 | 1 | 0 |
| `word_misc.go` | 2 | 2 | 0 |
| `word_noun.go` | 11 | 11 | 0 |
| `word_preposition.go` | 4 | 4 | 0 |
| `word_pronoun.go` | 9 | 9 | 0 |
| `word_verb.go` | 6 | 6 | 0 |
| `xml.go` | 1 | 1 | 0 |

## 逐文件明细

### `address.go` — 17/17
- 已对齐：`Address`→`addressInfo`、`Street`→`street`、`StreetNumber`→`streetNumber`、`StreetPrefix`→`streetPrefix`、`StreetName`→`streetName`、`StreetSuffix`→`streetSuffix`、`Unit`→`unit`、`City`→`city`、`State`→`state`、`StateAbr`→`stateAbbrev`、`Zip`→`zip`、`Country`→`country`、`CountryAbr`→`countryAbr`、`Latitude`→`latitude`、`LatitudeInRange`→`latitudeInRange`、`Longitude`→`longitude`、`LongitudeInRange`→`longitudeInRange`
- 未转写：无 ✅

### `airline.go` — 7/7
- 已对齐：`AirlineAircraftType`→`airlineAircraftType`、`AirlineAirplane`→`airlineAirplane`、`AirlineAirport`→`airlineAirport`、`AirlineAirportIATA`→`airlineAirportIATA`、`AirlineFlightNumber`→`airlineFlightNumber`、`AirlineRecordLocator`→`airlineRecordLocator`、`AirlineSeat`→`airlineSeat`
- 未转写：无 ✅

### `animal.go` — 7/7
- 已对齐：`PetName`→`petName`、`Animal`→`animal`、`AnimalType`→`animalType`、`FarmAnimal`→`farmAnimal`、`Cat`→`cat`、`Dog`→`dog`、`Bird`→`bird`
- 未转写：无 ✅

### `app.go` — 3/3
- 已对齐：`AppName`→`appName`、`AppVersion`→`appVersion`、`AppAuthor`→`appAuthor`
- 未转写：无 ✅

### `auth.go` — 2/2
- 已对齐：`Username`→`username`、`Password`→`password`
- 未转写：无 ✅

### `beer.go` — 8/8
- 已对齐：`BeerName`→`beerName`、`BeerStyle`→`beerStyle`、`BeerHop`→`beerHop`、`BeerYeast`→`beerYeast`、`BeerMalt`→`beerMalt`、`BeerAlcohol`→`beerAlcohol`、`BeerIbu`→`beerIbu`、`BeerBlg`→`beerBlg`
- 未转写：无 ✅

### `book.go` — 4/4
- 已对齐：`BookTitle`→`bookTitle`、`BookAuthor`→`bookAuthor`、`BookGenre`→`bookGenre`、`Book`→`book`
- 未转写：无 ✅

### `car.go` — 6/6
- 已对齐：`Car`→`car`、`CarType`→`carType`、`CarFuelType`→`carFuelType`、`CarTransmissionType`→`carTransmissionType`、`CarMaker`→`carMaker`、`CarModel`→`carModel`
- 未转写：无 ✅

### `celebrity.go` — 3/3
- 已对齐：`CelebrityActor`→`celebrityActor`、`CelebrityBusiness`→`celebrityBusiness`、`CelebritySport`→`celebritySport`
- 未转写：无 ✅

### `color.go` — 6/6
- 已对齐：`Color`→`color`、`NiceColors`→`niceColors`、`SafeColor`→`safeColor`、`HexColor`→`hexColor`、`RGBColor`→`rgbColor`、`HSLColor`→`hslColor`
- 未转写：无 ✅

### `company.go` — 10/10
- 已对齐：`Company`→`company`、`CompanySuffix`→`companySuffix`、`Blurb`→`blurb`、`BuzzWord`→`buzzWord`、`BS`→`bS`、`Job`→`jobInfo`、`JobTitle`→`jobTitle`、`JobDescriptor`→`jobDescriptor`、`JobLevel`→`jobLevel`、`Slogan`→`slogan`
- 未转写：无 ✅

### `csv.go` — 1/1
- 已对齐：`CSV`→`csv`
- 未转写：无 ✅

### `datetime.go` — 18/18
- 已对齐：`Date`→`date`、`PastDate`→`pastDate`、`FutureDate`→`futureDate`、`DateRange`→`dateRange`、`NanoSecond`→`nanosecond`、`Second`→`second`、`Minute`→`minute`、`Hour`→`hour`、`Day`→`day`、`WeekDay`→`weekday`、`Month`→`month`、`MonthString`→`monthString`、`Year`→`year`、`TimeZone`→`timezone`、`TimeZoneFull`→`timeZoneFull`、`TimeZoneRegion`→`timeZoneRegion`、`TimeZoneAbv`→`timeZoneAbv`、`TimeZoneOffset`→`timeZoneOffset`
- 未转写：无 ✅

### `emoji.go` — 24/24
- 已对齐：`Emoji`→`emoji`、`EmojiCategory`→`emojiCategory`、`EmojiAlias`→`emojiAlias`、`EmojiTag`→`emojiTag`、`EmojiFlag`→`emojiFlag`、`EmojiAnimal`→`emojiAnimal`、`EmojiFood`→`emojiFood`、`EmojiPlant`→`emojiPlant`、`EmojiMusic`→`emojiMusic`、`EmojiVehicle`→`emojiVehicle`、`EmojiSport`→`emojiSport`、`EmojiFace`→`emojiFace`、`EmojiHand`→`emojiHand`、`EmojiClothing`→`emojiClothing`、`EmojiLandmark`→`emojiLandmark`、`EmojiElectronics`→`emojiElectronics`、`EmojiGame`→`emojiGame`、`EmojiTools`→`emojiTools`、`EmojiWeather`→`emojiWeather`、`EmojiJob`→`emojiJob`、`EmojiPerson`→`emojiPerson`、`EmojiGesture`→`emojiGesture`、`EmojiCostume`→`emojiCostume`、`EmojiSentence`→`emojiSentence`
- 未转写：无 ✅

### `error.go` — 9/9
- 已对齐：`Error`→`error`、`ErrorObject`→`errorObject`、`ErrorDatabase`→`errorDatabase`、`ErrorGRPC`→`errorGRPC`、`ErrorHTTP`→`errorHTTP`、`ErrorHTTPClient`→`errorHTTPClient`、`ErrorHTTPServer`→`errorHTTPServer`、`ErrorRuntime`→`errorRuntime`、`ErrorValidation`→`errorValidation`
- 未转写：无 ✅

### `faker.go` — 3/3
- 已对齐：`New`→`Faker()`、`NewFaker`→`Faker()`、`Seed`→`Faker(seed)`
- 未转写：无 ✅

### `file.go` — 2/2
- 已对齐：`FileExtension`→`fileExtension`、`FileMimeType`→`fileMimeType`
- 未转写：无 ✅

### `finance.go` — 2/2
- 已对齐：`Cusip`→`cusip`、`Isin`→`isin`
- 未转写：无 ✅

### `food.go` — 8/8
- 已对齐：`Fruit`→`fruit`、`Vegetable`→`vegetable`、`Breakfast`→`breakfast`、`Lunch`→`lunch`、`Dinner`→`dinner`、`Drink`→`drink`、`Snack`→`snack`、`Dessert`→`dessert`
- 未转写：无 ✅

### `game.go` — 2/2
- 已对齐：`Gamertag`→`gamertag`、`Dice`→`dice`
- 未转写：无 ✅

### `generate.go` — 4/4
- 已对齐：`Generate`→`generate`、`FixedWidth`→`fixedWidth`、`Regex`→`regex`、`Map`→`map`
- 未转写：无 ✅

### `hacker.go` — 6/6
- 已对齐：`HackerPhrase`→`hackerPhrase`、`HackerAbbreviation`→`hackerAbbreviation`、`HackerAdjective`→`hackerAdjective`、`HackerNoun`→`hackerNoun`、`HackerVerb`→`hackerVerb`、`HackeringVerb`→`hackeringVerb`
- 未转写：无 ✅

### `hipster.go` — 3/3
- 已对齐：`HipsterWord`→`hipsterWord`、`HipsterSentence`→`hipsterSentence`、`HipsterParagraph`→`hipsterParagraph`
- 未转写：无 ✅

### `html.go` — 2/2
- 已对齐：`InputName`→`inputName`、`Svg`→`svg`
- 未转写：无 ✅

### `id.go` — 2/2
- 已对齐：`ID`→`id`、`UUID`→`uuid`
- 未转写：无 ✅

### `image.go` — 3/3
- 已对齐：`Image`→`image`、`ImageJpeg`→`imageJpeg`、`ImagePng`→`imagePng`
- 未转写：无 ✅

### `internet.go` — 18/18
- 已对齐：`DomainName`→`domainName`、`DomainSuffix`→`domainSuffix`、`URL`→`url`、`UrlSlug`→`urlSlug`、`HTTPMethod`→`httpMethod`、`IPv4Address`→`ipv4Address`、`IPv6Address`→`ipv6Address`、`MacAddress`→`macAddress`、`HTTPStatusCode`→`httpStatusCode`、`HTTPStatusCodeSimple`→`httpStatusCodeSimple`、`LogLevel`→`logLevel`、`UserAgent`→`userAgent`、`ChromeUserAgent`→`chromeUserAgent`、`FirefoxUserAgent`→`firefoxUserAgent`、`SafariUserAgent`→`safariUserAgent`、`OperaUserAgent`→`operaUserAgent`、`APIUserAgent`→`apiUserAgent`、`HTTPVersion`→`httpVersion`
- 未转写：无 ✅

### `json.go` — 1/1
- 已对齐：`JSON`→`json`
- 未转写：无 ✅

### `languages.go` — 4/4
- 已对齐：`Language`→`language`、`LanguageAbbreviation`→`languageAbbreviation`、`LanguageBCP`→`languageBCP`、`ProgrammingLanguage`→`programmingLanguage`
- 未转写：无 ✅

### `lookup.go` — 5/5
- 已对齐：`NewMapParams`→`newMapParams`、`GetRandomSimpleFunc`→`getRandomSimpleFunc`、`AddFuncLookup`→`addFuncLookup`、`GetFuncLookup`→`getFuncLookup`、`RemoveFuncLookup`→`removeFuncLookup`
- 未转写：无 ✅

### `minecraft.go` — 18/18
- 已对齐：`MinecraftOre`→`minecraftOre`、`MinecraftWood`→`minecraftWood`、`MinecraftArmorTier`→`minecraftArmorTier`、`MinecraftArmorPart`→`minecraftArmorPart`、`MinecraftWeapon`→`minecraftWeapon`、`MinecraftTool`→`minecraftTool`、`MinecraftDye`→`minecraftDye`、`MinecraftFood`→`minecraftFood`、`MinecraftAnimal`→`minecraftAnimal`、`MinecraftVillagerJob`→`minecraftVillagerJob`、`MinecraftVillagerStation`→`minecraftVillagerStation`、`MinecraftVillagerLevel`→`minecraftVillagerLevel`、`MinecraftMobPassive`→`minecraftMobPassive`、`MinecraftMobNeutral`→`minecraftMobNeutral`、`MinecraftMobHostile`→`minecraftMobHostile`、`MinecraftMobBoss`→`minecraftMobBoss`、`MinecraftBiome`→`minecraftBiome`、`MinecraftWeather`→`minecraftWeather`
- 未转写：无 ✅

### `misc.go` — 5/5
- 已对齐：`Bool`→`bool`、`ShuffleAnySlice`→`shuffleAnySlice`、`FlipACoin`→`flipACoin`、`RandomMapKey`→`randomMapKey`、`Categories`→`categories`
- 未转写：无 ✅

### `movie.go` — 3/3
- 已对齐：`MovieName`→`movieName`、`MovieGenre`→`movieGenre`、`Movie`→`movie`
- 未转写：无 ✅

### `number.go` — 23/23
- 已对齐：`Number`→`number`、`Uint`→`uint`、`UintN`→`uintN`、`Uint8`→`uint8`、`Uint16`→`uint16`、`Uint32`→`uint32`、`Uint64`→`uint64`、`UintRange`→`uintRange`、`Int`→`int`、`IntN`→`intN`、`Int8`→`int8`、`Int16`→`int16`、`Int32`→`int32`、`Int64`→`int64`、`IntRange`→`intRange`、`Float32`→`float32`、`Float32Range`→`float32Range`、`Float64`→`float64`、`Float64Range`→`float64Range`、`ShuffleInts`→`shuffleInts`、`RandomInt`→`randomInt`、`RandomUint`→`randomUint`、`HexUint`→`hexUint`
- 未转写：无 ✅

### `payment.go` — 16/16
- 已对齐：`Currency`→`currency`、`CurrencyShort`→`currencyShort`、`CurrencyLong`→`currencyLong`、`Price`→`price`、`CreditCard`→`creditCard`、`CreditCardType`→`creditCardType`、`CreditCardNumber`→`creditCardNumber`、`CreditCardExp`→`creditCardExp`、`CreditCardCvv`→`creditCardCvv`、`AchRouting`→`achRouting`、`AchAccount`→`achAccount`、`BitcoinAddress`→`bitcoinAddress`、`BitcoinPrivateKey`→`bitcoinPrivateKey`、`NanoAddress`→`nanoAddress`、`BankName`→`bankName`、`BankType`→`bankType`
- 未转写：无 ✅

### `person.go` — 20/20
- 已对齐：`Person`→`person`、`Name`→`name`、`FirstName`→`firstName`、`MiddleName`→`middleName`、`LastName`→`lastName`、`NamePrefix`→`namePrefix`、`NameSuffix`→`nameSuffix`、`Age`→`age`、`Ethnicity`→`ethnicity`、`SSN`→`ssn`、`EIN`→`ein`、`Gender`→`gender`、`Hobby`→`hobby`、`SocialMedia`→`socialMedia`、`Bio`→`bio`、`Contact`→`contact`、`Phone`→`phone`、`PhoneFormatted`→`phoneFormatted`、`Email`→`email`、`Teams`→`teams`
- 未转写：无 ✅

### `product.go` — 13/13
- 已对齐：`Product`→`product`、`ProductName`→`productName`、`ProductDescription`→`productDescription`、`ProductCategory`→`productCategory`、`ProductFeature`→`productFeature`、`ProductMaterial`→`productMaterial`、`ProductUPC`→`productUPC`、`ProductAudience`→`productAudience`、`ProductDimension`→`productDimension`、`ProductUseCase`→`productUseCase`、`ProductBenefit`→`productBenefit`、`ProductSuffix`→`productSuffix`、`ProductISBN`→`productISBN`
- 未转写：无 ✅

### `school.go` — 1/1
- 已对齐：`School`→`school`
- 未转写：无 ✅

### `slice.go` — 1/1
- 已对齐：`Slice`→`sliceFill`
- 未转写：无 ✅

### `song.go` — 8/8
- 已对齐：`SongName`→`songName`、`SongArtist`→`songArtist`、`SongGenre`→`songGenre`、`Song`→`song`、`AlbumName`→`albumName`、`AlbumGenre`→`albumGenre`、`AlbumLabel`→`albumLabel`、`Album`→`album`
- 未转写：无 ✅

### `sql.go` — 1/1
- 已对齐：`SQL`→`sql`
- 未转写：无 ✅

### `string.go` — 9/9
- 已对齐：`Letter`→`letter`、`LetterN`→`letterN`、`Vowel`→`vowel`、`Digit`→`digit`、`DigitN`→`digitN`、`Numerify`→`numerify`、`Lexify`→`lexify`、`ShuffleStrings`→`shuffleStrings`、`RandomString`→`randomString`
- 未转写：无 ✅

### `struct.go` — 1/1
- 已对齐：`Struct`→`structFill`
- 未转写：无 ✅

### `template.go` — 3/3
- 已对齐：`Template`→`template`、`Markdown`→`markdown`、`EmailText`→`emailText`
- 未转写：无 ✅

### `text.go` — 12/12
- 已对齐：`Comment`→`comment`、`Phrase`→`phrase`、`PhraseNoun`→`phraseNoun`、`PhraseVerb`→`phraseVerb`、`PhraseAdverb`→`phraseAdverb`、`PhrasePreposition`→`phrasePreposition`、`Sentence`→`sentence`、`Paragraph`→`paragraph`、`Question`→`question`、`Quote`→`quoteText`、`LoremIpsumSentence`→`loremIpsumSentence`、`LoremIpsumParagraph`→`loremIpsumParagraph`
- 未转写：无 ✅

### `weighted.go` — 1/1
- 已对齐：`Weighted`→`weighted`
- 未转写：无 ✅

### `word_adjective.go` — 8/8
- 已对齐：`Adjective`→`adjective`、`AdjectiveDescriptive`→`adjectiveDescriptive`、`AdjectiveQuantitative`→`adjectiveQuantitative`、`AdjectiveProper`→`adjectiveProper`、`AdjectiveDemonstrative`→`adjectiveDemonstrative`、`AdjectivePossessive`→`adjectivePossessive`、`AdjectiveInterrogative`→`adjectiveInterrogative`、`AdjectiveIndefinite`→`adjectiveIndefinite`
- 未转写：无 ✅

### `word_adverb.go` — 8/8
- 已对齐：`Adverb`→`adverb`、`AdverbManner`→`adverbManner`、`AdverbDegree`→`adverbDegree`、`AdverbPlace`→`adverbPlace`、`AdverbTimeDefinite`→`adverbTimeDefinite`、`AdverbTimeIndefinite`→`adverbTimeIndefinite`、`AdverbFrequencyDefinite`→`adverbFrequencyDefinite`、`AdverbFrequencyIndefinite`→`adverbFrequencyIndefinite`
- 未转写：无 ✅

### `word_connective.go` — 7/7
- 已对齐：`Connective`→`connective`、`ConnectiveTime`→`connectiveTime`、`ConnectiveComparative`→`connectiveComparative`、`ConnectiveComplaint`→`connectiveComplaint`、`ConnectiveListing`→`connectiveListing`、`ConnectiveCasual`→`connectiveCasual`、`ConnectiveExamplify`→`connectiveExamplify`
- 未转写：无 ✅

### `word_general.go` — 1/1
- 已对齐：`Word`→`word`
- 未转写：无 ✅

### `word_misc.go` — 2/2
- 已对齐：`Interjection`→`interjection`、`LoremIpsumWord`→`loremIpsumWord`
- 未转写：无 ✅

### `word_noun.go` — 11/11
- 已对齐：`Noun`→`noun`、`NounCommon`→`nounCommon`、`NounConcrete`→`nounConcrete`、`NounAbstract`→`nounAbstract`、`NounCollectivePeople`→`nounCollectivePeople`、`NounCollectiveAnimal`→`nounCollectiveAnimal`、`NounCollectiveThing`→`nounCollectiveThing`、`NounCountable`→`nounCountable`、`NounUncountable`→`nounUncountable`、`NounProper`→`nounProper`、`NounDeterminer`→`nounDeterminer`
- 未转写：无 ✅

### `word_preposition.go` — 4/4
- 已对齐：`Preposition`→`preposition`、`PrepositionSimple`→`prepositionSimple`、`PrepositionDouble`→`prepositionDouble`、`PrepositionCompound`→`prepositionCompound`
- 未转写：无 ✅

### `word_pronoun.go` — 9/9
- 已对齐：`Pronoun`→`pronoun`、`PronounPersonal`→`pronounPersonal`、`PronounObject`→`pronounObject`、`PronounPossessive`→`pronounPossessive`、`PronounReflective`→`pronounReflective`、`PronounIndefinite`→`pronounIndefinite`、`PronounDemonstrative`→`pronounDemonstrative`、`PronounInterrogative`→`pronounInterrogative`、`PronounRelative`→`pronounRelative`
- 未转写：无 ✅

### `word_verb.go` — 6/6
- 已对齐：`Verb`→`verb`、`VerbAction`→`verbAction`、`VerbTransitive`→`verbTransitive`、`VerbIntransitive`→`verbIntransitive`、`VerbLinking`→`verbLinking`、`VerbHelping`→`verbHelping`
- 未转写：无 ✅

### `xml.go` — 1/1
- 已对齐：`XML`→`xml`
- 未转写：无 ✅

## 仓颉侧新增（上游没有的便利方法）

- `bothify` — string formatting helper (not an upstream API)
- `capitalize` — string helper (not an upstream API)
- `hexDigit` — hex digit helper
- `shuffleString` — UTF-8 string shuffle helper
- `firstNameMale` — gender-specific variant of FirstName
- `firstNameFemale` — gender-specific variant of FirstName
- `nameMale` — gender-specific variant of Name
- `nameFemale` — gender-specific variant of Name
- `safeEmail` — variant of Contact/Email
- `freeEmail` — variant of Contact/Email
- `password(length!)` — Password with explicit length
- `int64Below` — bounded variant close to upstream IntN
- `numberOrMin` — empty-range tolerant variant of Number
- `float64Below` — bounded variant (not in upstream)
- `imageUrl` — placeholder image URL helper (not an upstream API)
- `productPrice` — price helper close to upstream Price
- `company/product helpers (companySuffix etc.)` — mapped via company.go

## 已知语义差异与命名调整

- `Address` / `Job`：上游返回 `*AddressInfo` / `*JobInfo` 结构体；本库对应方法为 `addressInfo()` / `jobInfo()`（另保留返回格式化字符串的便利方法 `address()` / `job()`）。
- `CarInfo.carType`、`CreditCardInfo.cardType`：上游字段名为 `type`，因 `type` 是仓颉关键字而改名。
- `countryCode()` 返回 ISO 3166-1 alpha-2；上游 `CountryAbr` 对应本库 `countryAbr()`（已对齐）。
- 上游 `New` / `NewFaker` / `Seed` 由构造函数 `Faker()` / `Faker(seed)` 承载（本库无常量全局 `GlobalFaker`，每个实例自带隔离随机源）。
- 上游 `Weighted` 返回 `(any, error)`；本库 `weighted<T>()` 对非法输入抛出 `IllegalArgumentException`。
- 上游 `Generate` 返回 `(string, error)`；本库 `generate()` 直接返回 `String`，所有 `{token}` 统一通过 `getFuncLookup` 解析并调用对应 `Generate`（覆盖上游模板数据里的 92 个 token），参数分割沿用上游 `funcLookupSplit`（支持 `[a,b]` 列表，空参数回退到默认值），随机数来自当前 `Faker` 实例。
- 上游 `ProductISBN(opts *ISBNOptions)` 的空指针默认值由仓颉可选参数 `productISBN(options!: ?ISBNOptions = None)` + `ISBNOptions` 类承载；空分隔符与未知版本的回退行为与上游一致。
- 上游 `Teams` / `RandomMapKey` / `Categories` 的 Go map 由 `HashMap` 承载：`teams()` 返回 `HashMap<String, Array<String>>`，重复队名按首次出现去重（与上游最新行为一致）且不修改入参数组；`randomMapKey()` 对空 map 返回 `None`（泛型约束 `K <: Hashable & Equatable<K> & Comparable<K>`，先按键排序再抽样以保证同种子可复现）；`categories()` 返回 `HashMap<String, Array<String>>`，数组为防御性拷贝。
- 上游 `ShuffleAnySlice(v any)` 通过反射原地打乱任意切片；本库为泛型 `shuffleAnySlice<T>(values: Array<T>): Array<T>`，原地打乱并返回同一数组。
- 上游 `Date` / `DateRange` 返回 Go `time.Time`，本库的 `date()` / `dateRange(start, end)` 使用 `YYYY-MM-DD` 字符串；`date` / `daterange` lookup 按上游参数格式输出字符串（支持 Go time layout 与 Java 时间模式）。
- 上游 `PastDate` / `FutureDate` 返回 Go `time.Time`（当前时间 ±1–12 小时，本地时区）；本库返回仓颉标准库 `std.time.DateTime`（`DateTime.now().addHours(∓number(1, 12))`），语义与取值范围一致。
- 上游 `Svg` 的 `SVGOptions.Type` 因 `type` 是关键字改名为 `svgType`；宽度/高度/类型/颜色为 0 或空时按上游规则随机（宽度和高度 100–500，类型取上游 `html.svg` 词表，颜色取 niceColors）；传入未知类型时和上游一样不画形状，只保留背景矩形。
- `BitcoinAddress`、`BitcoinPrivateKey`、`NanoAddress` 在上游只是按字符集随机拼字符串（Base58 与 Nano Base32），不涉及哈希或椭圆曲线；本库沿用相同的字符集、长度与前后缀规则。
- `lookup` 注册表：`Info` / `Param` / `MapParams` / `Field` 用普通类承载，`Info.Generate` 对应 `generate: ?(Faker, ?MapParams, Info) -> Any`，上游通过 `error` 返回的失败在仓颉侧改为抛异常；`Param.Type` / `Param.Default` 改名为 `paramType` / `defaultValue`；`GetFuncLookup` 返回 `?Info`（内部 `fields` 条目仍优先返回，且不能被 `RemoveFuncLookup` 删除）；`GetRandomSimpleFunc` 过滤 `params` 为空的条目、先按键排序再抽取，注册表为空时抛 `IllegalStateException`；`AddFuncLookup` 与上游一样在 `contentType` 为空时补 `text/plain`。内置函数元数据由 `scripts/gen_lookup_builtin.py` 从上游 `AddFuncLookup` 定义解析生成到 `src/lookup_builtin.cj`，当前注册 369 条，上游条目全部可用；`date`、`daterange`、`time`、`timerange` 由 `lookup_datetime_layout.cj` 提供 Java 时间模式到 Go layout 的转换（含 `EEE`/`EE`、`S`..`SSSSSSSSS`、`X`/`XX`/`XXX`、`zzz`、无引号 ISO `T` 和单个 `S` 字面量规则）、格式化与解析，`creditcardnumber` 使用 `CreditCardOptions(types:, bins:, gaps:)` 与 `creditCardNumber(options:)`。`Info` 上的 `getField` / `getString` / `getStringArray` / `getAny` / `getBool` / `getInt` / `getUint` / `getFloat64` / `getFloat32` / `getIntArray` / `getUintArray` / `getFloat32Array` 对应上游 `Get*` 读取器，默认值解析、类型解析与错误文案与上游一致。
- `Regex`：本库没有依赖 Go `regexp/syntax`，而是内嵌了一个按 RE2/Perl 语法子集写的递归下降解析器，再按上游 `generate.go` 的保留量（`regexReserve`）和长度上限（`len(regexStr)*100`）逐节点生成；支持字面量、字符类（含 POSIX 类、`\p{...}`、`\P{...}`、Unicode 属性与脚本名）、`.`、锚点、`\b`/`\B`、捕获/非捕获/命名分组、`* + ? {m,n}`（含非贪婪后缀）以及内联和分组作用域的 `i/m/s/U` 标志。非法或未支持的语法和上游一样返回 `Could not parse regex string`；`lookupRegex` 对 `str` 参数超过 500 字符抛出 `IllegalArgumentException`（文案与上游一致）。`\p{...}` 的 Unicode 类别/脚本在仓颉标准库没有直接查表接口，本库用代表性码位区间近似，因此生成结果保证落在对应类别里，但具体字符分布与上游不是逐字符一致。
- `Map`：本库 `map()` 返回 `HashMap<String, Any>`（上游返回 `map[string]any`），键值生成顺序与类型分布照搬上游 `mapFunc`：数量 `number(3,10)`，值在 string/int/float/slice/map 里等概率选，字符串值再按 lorem/bs/job/name/address 分支生成，slice 为 3–10 个词，嵌套 map 只含一组键值；`json_value.cj` 支持把 `HashMap<String, Any>` 递归转成 JSON 对象，所以 map 结果可以直接放进 JSON/XML/SQL/CSV 字段和模板占位符。
- `Template`：本库实现了一个按 Go `text/template` 子集写的解析器和求值器，支持 `{{...}}` 动作、注释、`{{-`/`-}}` 空白裁剪、`$var :=`/`=` 变量、`if`/`else if`/`else`/`end`、`range`/`else`/`end`（数组按值/下标，map 按排序后的键；含 Go 语义的 `break`/`continue`，解析期校验只能在 `range` 内使用）、`with`/`else`/`end`、`define`/`template`/`block` 具名模板（解析期收集定义、重复定义/根名冲突检查、调用模板独立 `$` 与变量作用域、递归深度上限 1000）、管道、字符串/整数/浮点/布尔/nil 字面量、`.`/`.Data` 字段与 `$var.Field` 链、括号子管道；内置 `eq`/`ne`/`lt`/`le`/`gt`/`ge`/`not`/`and`/`or`/`len`/`index`/`slice`/`print`/`printf`/`println`/`html`/`js`/`urlquery` 与上游 `templateFuncMap` 的 `ToUpper`/`ToLower`/`IntRange`/`ToInt`/`ToFloat`/`ToString`/`ToDate`/`SliceAny`/`SliceString`/`SliceUInt`/`SliceInt`/`SliceF32`（`ToUpper`/`ToLower` 使用仓颉标准库 Unicode 简单大小写映射）。`TemplateOptions` 对应上游 `TemplateOptions`：`funcs` 是 `HashMap<String, (Array<Any>) -> Any>`，`data` 是 `Any`；`Faker.template(template, options:)` 出错时抛 `IllegalArgumentException`，空模板文案与上游一致（`template parameter is empty`）。`printf` 按 Go `fmt` 语义实现标志（`-`/`+`/`#`/空格/`0`）、宽度与 `.精度`（含 `*` 和 `[n]` 显式参数索引，支持宽度/精度/动词组合重排与 `BADINDEX` 错误标记，重排后不输出 `EXTRA`）、`%v`/`%s`/`%q`/`%d`/`%b`/`%o`/`%O`/`%x`/`%X`/`%c`/`%U`/`%f`/`%F`/`%e`/`%E`/`%g`/`%G`/`%t`/`%T`/`%%`、Go 风格引号转义/十六进制字节输出和 `%!` 错误标记；浮点 `%f/%e/%g` 用 `Decimal` 精确转换与半偶舍入，`%g` 最短表示逐位回读验证到原值。与上游的差异：仓颉没有反射，366 个零参 Faker 方法由 `scripts/gen_template_funcs.py` 生成分发，带参数的方法在 `template_faker_params.cj` 手写（覆盖上游 `TestTemplate_misc` 里的入口）；`printf` 不支持浮点 `%b`/`%x`/`%X`，复合值只实现 `%v`/`%T`（`%#v` 复合值回退到 `%v`），字节数组仅支持 `%v`/`%x`/`%X`，类型名按仓颉类型近似映射，`printf` 无参数或格式参数非字符串时抛 `IllegalArgumentException`；`ToDate` 返回规范化的 `YYYY-MM-DD` 字符串（非法输入返回本地当天日期），便于直接传给本库的 `dateRange(start, end)`；模板递归调用上限 1000（Go 为 100000）；`slice` 对字符串按字节切分，切在 UTF-8 字符中间时抛 `IllegalArgumentException`（Go 允许非法字节串）；`js` 对非 ASCII 可打印字符的判断用常见控制/格式/私有区范围近似 Go 的 `unicode.IsPrint`；`ToUpper`/`ToLower` 的 Unicode 简单映射来自 `std.unicode`，部分非 ASCII 字符（例如部分格鲁吉亚/切罗基字母）的映射与 Go 的 Unicode 版本可能有差异。
- `Markdown`：`markdown(options:)` 内嵌上游 `templateMarkdown` 模板并用同一套模板求值器渲染，因此输出结构、开头的空行和结尾换行与上游一致；`MarkdownOptions` 与上游一样是空类，`markdown` 的 lookup 回调无参数。
- `EmailText`：`emailText(options:)` 内嵌上游 `templateEmail` 并用同一套求值器渲染，`EmailOptions` 为空类，`email_text` lookup 回调无参数；三次 `Paragraph`、随机问候/正文/落款和 `FirstName`/`LastName`/`Email`/`PhoneFormatted` 签名与原模板一致。
- `Image` / `ImageJpeg` / `ImagePng`：`image(width, height)` 返回 `RGBAImage`（`width`/`height`/`stride`/`pixels`、`rgbaAt`、`setRGBA` 和与 Go `fmt.Sprint(*image.RGBA)` 一致的 `toString()`），按上游 x 外层、y 内层顺序逐像素生成不透明 RGBA；`imageJpeg(width, height)` 返回 `Array<Byte>`，移植 Go 标准库 `image/jpeg` 的默认质量 75、4:2:0 基线和整数 DCT（含 IJG jfdctint 算法），固定像素下与 Go 编码器逐字节一致；`imagePng(width, height)` 返回 `Array<Byte>`，输出 8 位真彩色 PNG，行过滤为 0、zlib 使用 stored deflate 块，解码像素与图像完全一致但压缩字节与 Go 不同；`imagejpeg`/`imagepng` lookup 回调按上游校验宽度/高度在 10–999 并返回字节数组。模板入口 `{{Image}}`、`{{ImageJpeg}}`、`{{ImagePng}}` 分别按 Go 风格打印 RGBA 结构和字节数组。
- `CreditCardNumber`：上游接受 `*CreditCardOptions`；本库的 `creditCardNumber(options: CreditCardOptions)` 实现 `Types`/`Bins`/`Gaps`（字段名 `types`/`bins`/`gaps`），无参 `creditCardNumber()` 委托给默认选项（等价上游传 `nil`），`creditcardnumber` lookup 使用带选项的实现；`types` 的每一项既可以是网络键（如 `american-express`），也可以是 `creditCardType()` 返回的显示名（如 `American Express`，查找时转小写并把空格换成 `-`），未知值回退到随机网络。`creditCardType()` 从 11 个网络返回显示名，`creditCard()` 按卡组织生成对应长度卡号、3/4 位安全码（`codeSize`）和当前年份 +1..+10 的有效期；`creditCardCvv()` 使用 `digitN(3)`，`creditCardExp()` 的年份随系统当前年份变化。
- `Struct` / `Slice`：仓颉没有 Go 结构体标签和跨版本可写字段反射，因此本库提供 `@FakeFill` 派生宏（`import gofakeit4cj.macros.*`）和 `FakeField`/`FakeSize`/`FakeFormat` 注解，宏为标注的类生成 `FakeFillable` 实现；`Faker.structFill(target)` 填充 `@FakeField["{...}"]`、`@FakeField["skip"]`/`["-"]`、`@FakeSize["3"]`/`["2,6"]`、`@FakeFormat["..."]` 标注的 public var 字段，支持 String、Int8/16/32/64、UInt8/16/32/64、Float32/64、Bool、DateTime、Array/ArrayList/HashMap（含嵌套）、嵌套类、可空类/标量、自定义 `Fakeable` 与 lookup 标签字段，递归深度由 `Faker.recursiveDepth`（默认 10，对应上游 `RecursiveDepth`）控制；`DateTime` 字段按上游 `rTime` 语义处理：无标签生成 1970–2037 年的随机 UTC 时间，`{date}` 按 RFC3339 解析，`@FakeFormat` 按 Java 模式/Layout 解析，否则按 Go `time.Time.String()` 布局解析，兼容单位/双位数字段和多余尾部文本，解析保留时区偏移但不保留 Go `Location` 名称；`Faker.sliceFill(values)` 对 13 种内置元素类型（含 `DateTime`）的数组有重载，空数组随机取 1–10 个元素，类/自定义元素通过工厂重载 `sliceFill(values, factory)` 创建并填充。与上游差异：目标必须是类并且字段声明为 public var，嵌套类需有无参构造函数，泛型类不支持；`structFill` 返回填充后的对象，`sliceFill` 返回新数组，失败通过 `IllegalArgumentException` 抛出；`Fakeable.fake(faker)` 返回 `Any`、`FakeFillable.fakeFill(faker, depth)` 直接修改自身。
- `CSV` / `JSON` / `XML` / `SQL` / `FixedWidth`：上游通过 `error` 返回参数错误，本库改为抛 `IllegalArgumentException`；返回类型统一为 `String`（上游 `[]byte` 的输出在仓颉侧用 `String` 承载）；选项类为 `CSVOptions` / `JSONOptions` / `XMLOptions` / `SQLOptions` / `FixedWidthOptions`，传入 `None`（`SQL` 除外，须显式传 `SQLOptions`）时按上游规则生成随机选项；上游 `JSONOptions.Type` / `XMLOptions.Type` 因关键字改名为 `jsonType` / `xmlType`，`FixedWidth` 方法名为 `fixedWidth`。CSV 转义、JSON 四空格缩进与有序键、XML 元素转义与默认 `xml`/`record` 根名、SQL 单引号翻倍与时间加引号、FixedWidth 的 `max(字符数+5)` 列宽和行尾去空格都按上游实现；嵌套字段中 `[]byte` 输出（如 JSON 里放 JSON）按原始 JSON 嵌入并保留数字字面量，若内容不是合法 JSON 则按普通文本处理；SQL 字段的 lookup 回调返回 `Option<Any>.None` 时无论 `output` 类型都写为 `NULL`（对应上游 nil/空指针值），`Some(v)` 解包后按 `v` 写入，仓颉没有 Go 的 typed nil 指针。

## 尚未转写的 0 个函数

- 无：上游 382 个包级函数已全部对齐（含 `Struct`/`Slice` 的 `@FakeFill` 方案与 `Image`/`ImageJpeg`/`ImagePng` 编码器）。

## 说明

- 词表数据由 `scripts/parse_gofakeit_data.py` + `scripts/gen_cj_upstream.py` 从上游 `data/*.go` 自动生成至 `src/upstream_data.cj`、`src/upstream_pick.cj`；pick 测试由 `scripts/gen_pick_tests.py` 生成。
- lookup 内置元数据由 `scripts/gen_lookup_builtin.py` 从上游 `AddFuncLookup` 定义生成至 `src/lookup_builtin.cj`；`scripts/gen_api_doc.py` 生成 `docs/api.md`。
- 覆盖矩阵更新后方可宣称“全量转写”；当前状态：**382 / 382（100.0%）**。
