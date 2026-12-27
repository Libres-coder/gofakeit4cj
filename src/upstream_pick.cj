package gofakeit4cj

// AUTO-GENERATED pick-based API methods (upstream gofakeit, MIT License).
// Regenerate with scripts/gen_cj_upstream.py — do not edit by hand.

extend Faker {
    /// Upstream gofakeit `CountryAbr`: random `address.country_abr` entry.
    public func countryAbr(): String {
        return D_ADDRESS_COUNTRY_ABR[nextIndex(D_ADDRESS_COUNTRY_ABR.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AirlineAircraftType`: random `airline.aircraft_type` entry.
    public func airlineAircraftType(): String {
        return D_AIRLINE_AIRCRAFT_TYPE[nextIndex(D_AIRLINE_AIRCRAFT_TYPE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AirlineAirplane`: random `airline.airplane` entry.
    public func airlineAirplane(): String {
        return D_AIRLINE_AIRPLANE[nextIndex(D_AIRLINE_AIRPLANE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AirlineAirport`: random `airline.airport` entry.
    public func airlineAirport(): String {
        return D_AIRLINE_AIRPORT[nextIndex(D_AIRLINE_AIRPORT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AirlineAirportIATA`: random `airline.iata` entry.
    public func airlineAirportIATA(): String {
        return D_AIRLINE_IATA[nextIndex(D_AIRLINE_IATA.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PetName`: random `animal.petname` entry.
    public func petName(): String {
        return D_ANIMAL_PETNAME[nextIndex(D_ANIMAL_PETNAME.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `Animal`: random `animal.animal` entry.
    public func animal(): String {
        return D_ANIMAL_ANIMAL[nextIndex(D_ANIMAL_ANIMAL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AnimalType`: random `animal.type` entry.
    public func animalType(): String {
        return D_ANIMAL_TYPE[nextIndex(D_ANIMAL_TYPE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `FarmAnimal`: random `animal.farm` entry.
    public func farmAnimal(): String {
        return D_ANIMAL_FARM[nextIndex(D_ANIMAL_FARM.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `Cat`: random `animal.cat` entry.
    public func cat(): String {
        return D_ANIMAL_CAT[nextIndex(D_ANIMAL_CAT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `Dog`: random `animal.dog` entry.
    public func dog(): String {
        return D_ANIMAL_DOG[nextIndex(D_ANIMAL_DOG.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `Bird`: random `animal.bird` entry.
    public func bird(): String {
        return D_ANIMAL_BIRD[nextIndex(D_ANIMAL_BIRD.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BeerName`: random `beer.name` entry.
    public func beerName(): String {
        return D_BEER_NAME[nextIndex(D_BEER_NAME.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BeerStyle`: random `beer.style` entry.
    public func beerStyle(): String {
        return D_BEER_STYLE[nextIndex(D_BEER_STYLE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BeerHop`: random `beer.hop` entry.
    public func beerHop(): String {
        return D_BEER_HOP[nextIndex(D_BEER_HOP.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BeerYeast`: random `beer.yeast` entry.
    public func beerYeast(): String {
        return D_BEER_YEAST[nextIndex(D_BEER_YEAST.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BeerMalt`: random `beer.malt` entry.
    public func beerMalt(): String {
        return D_BEER_MALT[nextIndex(D_BEER_MALT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BookTitle`: random `book.title` entry.
    public func bookTitle(): String {
        return D_BOOKS_TITLE[nextIndex(D_BOOKS_TITLE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BookAuthor`: random `book.author` entry.
    public func bookAuthor(): String {
        return D_BOOKS_AUTHOR[nextIndex(D_BOOKS_AUTHOR.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BookGenre`: random `book.genre` entry.
    public func bookGenre(): String {
        return D_BOOKS_GENRE[nextIndex(D_BOOKS_GENRE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `CarType`: random `car.type` entry.
    public func carType(): String {
        return D_CAR_TYPE[nextIndex(D_CAR_TYPE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `CarFuelType`: random `car.fuel_type` entry.
    public func carFuelType(): String {
        return D_CAR_FUEL_TYPE[nextIndex(D_CAR_FUEL_TYPE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `CarTransmissionType`: random `car.transmission_type` entry.
    public func carTransmissionType(): String {
        return D_CAR_TRANSMISSION_TYPE[nextIndex(D_CAR_TRANSMISSION_TYPE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `CarMaker`: random `car.maker` entry.
    public func carMaker(): String {
        return D_CAR_MAKER[nextIndex(D_CAR_MAKER.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `CarModel`: random `car.model` entry.
    public func carModel(): String {
        return D_CAR_MODEL[nextIndex(D_CAR_MODEL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `CelebrityActor`: random `celebrity.actor` entry.
    public func celebrityActor(): String {
        return D_CELEBRITY_ACTOR[nextIndex(D_CELEBRITY_ACTOR.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `CelebrityBusiness`: random `celebrity.business` entry.
    public func celebrityBusiness(): String {
        return D_CELEBRITY_BUSINESS[nextIndex(D_CELEBRITY_BUSINESS.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `CelebritySport`: random `celebrity.sport` entry.
    public func celebritySport(): String {
        return D_CELEBRITY_SPORT[nextIndex(D_CELEBRITY_SPORT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `Blurb`: random `company.blurb` entry.
    public func blurb(): String {
        return D_COMPANY_BLURB[nextIndex(D_COMPANY_BLURB.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BuzzWord`: random `company.buzzwords` entry.
    public func buzzWord(): String {
        return D_COMPANY_BUZZWORDS[nextIndex(D_COMPANY_BUZZWORDS.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BS`: random `company.bs` entry.
    public func bS(): String {
        return D_COMPANY_BS[nextIndex(D_COMPANY_BS.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `TimeZoneFull`: random `timezone.full` entry.
    public func timeZoneFull(): String {
        return D_TIMEZONE_FULL[nextIndex(D_TIMEZONE_FULL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `TimeZoneRegion`: random `timezone.region` entry.
    public func timeZoneRegion(): String {
        return D_TIMEZONE_REGION[nextIndex(D_TIMEZONE_REGION.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `TimeZoneAbv`: random `timezone.abr` entry.
    public func timeZoneAbv(): String {
        return D_TIMEZONE_ABR[nextIndex(D_TIMEZONE_ABR.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiCategory`: random `emoji.category` entry.
    public func emojiCategory(): String {
        return D_EMOJI_CATEGORY[nextIndex(D_EMOJI_CATEGORY.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiAlias`: random `emoji.alias` entry.
    public func emojiAlias(): String {
        return D_EMOJI_ALIAS[nextIndex(D_EMOJI_ALIAS.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiTag`: random `emoji.tag` entry.
    public func emojiTag(): String {
        return D_EMOJI_TAG[nextIndex(D_EMOJI_TAG.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiFlag`: random `emoji.flag` entry.
    public func emojiFlag(): String {
        return D_EMOJI_FLAG[nextIndex(D_EMOJI_FLAG.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiAnimal`: random `emoji.animal` entry.
    public func emojiAnimal(): String {
        return D_EMOJI_ANIMAL[nextIndex(D_EMOJI_ANIMAL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiFood`: random `emoji.food` entry.
    public func emojiFood(): String {
        return D_EMOJI_FOOD[nextIndex(D_EMOJI_FOOD.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiPlant`: random `emoji.plant` entry.
    public func emojiPlant(): String {
        return D_EMOJI_PLANT[nextIndex(D_EMOJI_PLANT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiMusic`: random `emoji.music` entry.
    public func emojiMusic(): String {
        return D_EMOJI_MUSIC[nextIndex(D_EMOJI_MUSIC.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiVehicle`: random `emoji.vehicle` entry.
    public func emojiVehicle(): String {
        return D_EMOJI_VEHICLE[nextIndex(D_EMOJI_VEHICLE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiSport`: random `emoji.sport` entry.
    public func emojiSport(): String {
        return D_EMOJI_SPORT[nextIndex(D_EMOJI_SPORT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiFace`: random `emoji.face` entry.
    public func emojiFace(): String {
        return D_EMOJI_FACE[nextIndex(D_EMOJI_FACE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiHand`: random `emoji.hand` entry.
    public func emojiHand(): String {
        return D_EMOJI_HAND[nextIndex(D_EMOJI_HAND.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiClothing`: random `emoji.clothing` entry.
    public func emojiClothing(): String {
        return D_EMOJI_CLOTHING[nextIndex(D_EMOJI_CLOTHING.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiLandmark`: random `emoji.landmark` entry.
    public func emojiLandmark(): String {
        return D_EMOJI_LANDMARK[nextIndex(D_EMOJI_LANDMARK.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiElectronics`: random `emoji.electronics` entry.
    public func emojiElectronics(): String {
        return D_EMOJI_ELECTRONICS[nextIndex(D_EMOJI_ELECTRONICS.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiGame`: random `emoji.game` entry.
    public func emojiGame(): String {
        return D_EMOJI_GAME[nextIndex(D_EMOJI_GAME.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiTools`: random `emoji.tools` entry.
    public func emojiTools(): String {
        return D_EMOJI_TOOLS[nextIndex(D_EMOJI_TOOLS.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiWeather`: random `emoji.weather` entry.
    public func emojiWeather(): String {
        return D_EMOJI_WEATHER[nextIndex(D_EMOJI_WEATHER.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiJob`: random `emoji.job` entry.
    public func emojiJob(): String {
        return D_EMOJI_JOB[nextIndex(D_EMOJI_JOB.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiPerson`: random `emoji.person` entry.
    public func emojiPerson(): String {
        return D_EMOJI_PERSON[nextIndex(D_EMOJI_PERSON.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiGesture`: random `emoji.gesture` entry.
    public func emojiGesture(): String {
        return D_EMOJI_GESTURE[nextIndex(D_EMOJI_GESTURE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `EmojiCostume`: random `emoji.costume` entry.
    public func emojiCostume(): String {
        return D_EMOJI_COSTUME[nextIndex(D_EMOJI_COSTUME.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `FileExtension`: random `file.extension` entry.
    public func fileExtension(): String {
        return D_FILES_EXTENSION[nextIndex(D_FILES_EXTENSION.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `FileMimeType`: random `file.mime_type` entry.
    public func fileMimeType(): String {
        return D_FILES_MIME_TYPE[nextIndex(D_FILES_MIME_TYPE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `Fruit`: random `food.fruit` entry.
    public func fruit(): String {
        return D_FOOD_FRUIT[nextIndex(D_FOOD_FRUIT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `Vegetable`: random `food.vegetable` entry.
    public func vegetable(): String {
        return D_FOOD_VEGETABLE[nextIndex(D_FOOD_VEGETABLE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `HackerAbbreviation`: random `hacker.abbreviation` entry.
    public func hackerAbbreviation(): String {
        return D_HACKER_ABBREVIATION[nextIndex(D_HACKER_ABBREVIATION.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `HackerAdjective`: random `hacker.adjective` entry.
    public func hackerAdjective(): String {
        return D_HACKER_ADJECTIVE[nextIndex(D_HACKER_ADJECTIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `HackerNoun`: random `hacker.noun` entry.
    public func hackerNoun(): String {
        return D_HACKER_NOUN[nextIndex(D_HACKER_NOUN.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `HackerVerb`: random `hacker.verb` entry.
    public func hackerVerb(): String {
        return D_HACKER_VERB[nextIndex(D_HACKER_VERB.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `HackeringVerb`: random `hacker.ingverb` entry.
    public func hackeringVerb(): String {
        return D_HACKER_INGVERB[nextIndex(D_HACKER_INGVERB.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `HipsterWord`: random `hipster.word` entry.
    public func hipsterWord(): String {
        return D_HIPSTER_WORD[nextIndex(D_HIPSTER_WORD.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `InputName`: random `html.input_name` entry.
    public func inputName(): String {
        return D_HTML_INPUT_NAME[nextIndex(D_HTML_INPUT_NAME.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `HTTPVersion`: random `internet.http_version` entry.
    public func httpVersion(): String {
        return D_INTERNET_HTTP_VERSION[nextIndex(D_INTERNET_HTTP_VERSION.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `Language`: random `language.long` entry.
    public func language(): String {
        return D_LANGUAGES_LONG[nextIndex(D_LANGUAGES_LONG.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `LanguageAbbreviation`: random `language.short` entry.
    public func languageAbbreviation(): String {
        return D_LANGUAGES_SHORT[nextIndex(D_LANGUAGES_SHORT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `LanguageBCP`: random `language.bcp` entry.
    public func languageBCP(): String {
        return D_LANGUAGES_BCP[nextIndex(D_LANGUAGES_BCP.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ProgrammingLanguage`: random `language.programming` entry.
    public func programmingLanguage(): String {
        return D_LANGUAGES_PROGRAMMING[nextIndex(D_LANGUAGES_PROGRAMMING.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftOre`: random `minecraft.ore` entry.
    public func minecraftOre(): String {
        return D_MINECRAFT_ORE[nextIndex(D_MINECRAFT_ORE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftWood`: random `minecraft.wood` entry.
    public func minecraftWood(): String {
        return D_MINECRAFT_WOOD[nextIndex(D_MINECRAFT_WOOD.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftArmorTier`: random `minecraft.armortier` entry.
    public func minecraftArmorTier(): String {
        return D_MINECRAFT_ARMORTIER[nextIndex(D_MINECRAFT_ARMORTIER.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftArmorPart`: random `minecraft.armorpart` entry.
    public func minecraftArmorPart(): String {
        return D_MINECRAFT_ARMORPART[nextIndex(D_MINECRAFT_ARMORPART.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftWeapon`: random `minecraft.weapon` entry.
    public func minecraftWeapon(): String {
        return D_MINECRAFT_WEAPON[nextIndex(D_MINECRAFT_WEAPON.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftTool`: random `minecraft.tool` entry.
    public func minecraftTool(): String {
        return D_MINECRAFT_TOOL[nextIndex(D_MINECRAFT_TOOL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftDye`: random `minecraft.dye` entry.
    public func minecraftDye(): String {
        return D_MINECRAFT_DYE[nextIndex(D_MINECRAFT_DYE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftFood`: random `minecraft.food` entry.
    public func minecraftFood(): String {
        return D_MINECRAFT_FOOD[nextIndex(D_MINECRAFT_FOOD.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftAnimal`: random `minecraft.animal` entry.
    public func minecraftAnimal(): String {
        return D_MINECRAFT_ANIMAL[nextIndex(D_MINECRAFT_ANIMAL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftVillagerJob`: random `minecraft.villagerjob` entry.
    public func minecraftVillagerJob(): String {
        return D_MINECRAFT_VILLAGERJOB[nextIndex(D_MINECRAFT_VILLAGERJOB.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftVillagerStation`: random `minecraft.villagerstation` entry.
    public func minecraftVillagerStation(): String {
        return D_MINECRAFT_VILLAGERSTATION[nextIndex(D_MINECRAFT_VILLAGERSTATION.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftVillagerLevel`: random `minecraft.villagerlevel` entry.
    public func minecraftVillagerLevel(): String {
        return D_MINECRAFT_VILLAGERLEVEL[nextIndex(D_MINECRAFT_VILLAGERLEVEL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftMobPassive`: random `minecraft.mobpassive` entry.
    public func minecraftMobPassive(): String {
        return D_MINECRAFT_MOBPASSIVE[nextIndex(D_MINECRAFT_MOBPASSIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftMobNeutral`: random `minecraft.mobneutral` entry.
    public func minecraftMobNeutral(): String {
        return D_MINECRAFT_MOBNEUTRAL[nextIndex(D_MINECRAFT_MOBNEUTRAL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftMobHostile`: random `minecraft.mobhostile` entry.
    public func minecraftMobHostile(): String {
        return D_MINECRAFT_MOBHOSTILE[nextIndex(D_MINECRAFT_MOBHOSTILE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftMobBoss`: random `minecraft.mobboss` entry.
    public func minecraftMobBoss(): String {
        return D_MINECRAFT_MOBBOSS[nextIndex(D_MINECRAFT_MOBBOSS.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftBiome`: random `minecraft.biome` entry.
    public func minecraftBiome(): String {
        return D_MINECRAFT_BIOME[nextIndex(D_MINECRAFT_BIOME.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MinecraftWeather`: random `minecraft.weather` entry.
    public func minecraftWeather(): String {
        return D_MINECRAFT_WEATHER[nextIndex(D_MINECRAFT_WEATHER.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MovieName`: random `movie.name` entry.
    public func movieName(): String {
        return D_MOVIES_NAME[nextIndex(D_MOVIES_NAME.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MovieGenre`: random `movie.genre` entry.
    public func movieGenre(): String {
        return D_MOVIES_GENRE[nextIndex(D_MOVIES_GENRE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BankName`: random `bank.name` entry.
    public func bankName(): String {
        return D_BANK_NAME[nextIndex(D_BANK_NAME.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `BankType`: random `bank.type` entry.
    public func bankType(): String {
        return D_BANK_TYPE[nextIndex(D_BANK_TYPE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `MiddleName`: random `person.middle` entry.
    public func middleName(): String {
        return D_PERSON_MIDDLE[nextIndex(D_PERSON_MIDDLE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `Ethnicity`: random `person.ethnicity` entry.
    public func ethnicity(): String {
        return D_PERSON_ETHNICITY[nextIndex(D_PERSON_ETHNICITY.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ProductFeature`: random `product.feature` entry.
    public func productFeature(): String {
        return D_PRODUCT_FEATURE[nextIndex(D_PRODUCT_FEATURE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ProductMaterial`: random `product.material` entry.
    public func productMaterial(): String {
        return D_PRODUCT_MATERIAL[nextIndex(D_PRODUCT_MATERIAL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ProductDimension`: random `product.dimension` entry.
    public func productDimension(): String {
        return D_PRODUCT_DIMENSION[nextIndex(D_PRODUCT_DIMENSION.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ProductUseCase`: random `product.use_case` entry.
    public func productUseCase(): String {
        return D_PRODUCT_USE_CASE[nextIndex(D_PRODUCT_USE_CASE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ProductBenefit`: random `product.benefit` entry.
    public func productBenefit(): String {
        return D_PRODUCT_BENEFIT[nextIndex(D_PRODUCT_BENEFIT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ProductSuffix`: random `product.suffix` entry.
    public func productSuffix(): String {
        return D_PRODUCT_SUFFIX[nextIndex(D_PRODUCT_SUFFIX.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `SongName`: random `song.name` entry.
    public func songName(): String {
        return D_SONGS_NAME[nextIndex(D_SONGS_NAME.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `SongArtist`: random `song.artist` entry.
    public func songArtist(): String {
        return D_SONGS_ARTIST[nextIndex(D_SONGS_ARTIST.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `SongGenre`: random `song.genre` entry.
    public func songGenre(): String {
        return D_SONGS_GENRE[nextIndex(D_SONGS_GENRE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AlbumName`: random `song.album` entry.
    public func albumName(): String {
        return D_SONGS_ALBUM[nextIndex(D_SONGS_ALBUM.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AlbumGenre`: random `song.genre` entry.
    public func albumGenre(): String {
        return D_SONGS_GENRE[nextIndex(D_SONGS_GENRE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AlbumLabel`: random `song.label` entry.
    public func albumLabel(): String {
        return D_SONGS_LABEL[nextIndex(D_SONGS_LABEL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `Phrase`: random `text.phrase` entry.
    public func phrase(): String {
        return D_TEXT_PHRASE[nextIndex(D_TEXT_PHRASE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdjectiveDescriptive`: random `word.adjective_descriptive` entry.
    public func adjectiveDescriptive(): String {
        return D_WORD_ADJECTIVE_DESCRIPTIVE[nextIndex(D_WORD_ADJECTIVE_DESCRIPTIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdjectiveQuantitative`: random `word.adjective_quantitative` entry.
    public func adjectiveQuantitative(): String {
        return D_WORD_ADJECTIVE_QUANTITATIVE[nextIndex(D_WORD_ADJECTIVE_QUANTITATIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdjectiveProper`: random `word.adjective_proper` entry.
    public func adjectiveProper(): String {
        return D_WORD_ADJECTIVE_PROPER[nextIndex(D_WORD_ADJECTIVE_PROPER.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdjectiveDemonstrative`: random `word.adjective_demonstrative` entry.
    public func adjectiveDemonstrative(): String {
        return D_WORD_ADJECTIVE_DEMONSTRATIVE[nextIndex(D_WORD_ADJECTIVE_DEMONSTRATIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdjectivePossessive`: random `word.adjective_possessive` entry.
    public func adjectivePossessive(): String {
        return D_WORD_ADJECTIVE_POSSESSIVE[nextIndex(D_WORD_ADJECTIVE_POSSESSIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdjectiveInterrogative`: random `word.adjective_interrogative` entry.
    public func adjectiveInterrogative(): String {
        return D_WORD_ADJECTIVE_INTERROGATIVE[nextIndex(D_WORD_ADJECTIVE_INTERROGATIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdjectiveIndefinite`: random `word.adjective_indefinite` entry.
    public func adjectiveIndefinite(): String {
        return D_WORD_ADJECTIVE_INDEFINITE[nextIndex(D_WORD_ADJECTIVE_INDEFINITE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdverbManner`: random `word.adverb_manner` entry.
    public func adverbManner(): String {
        return D_WORD_ADVERB_MANNER[nextIndex(D_WORD_ADVERB_MANNER.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdverbDegree`: random `word.adverb_degree` entry.
    public func adverbDegree(): String {
        return D_WORD_ADVERB_DEGREE[nextIndex(D_WORD_ADVERB_DEGREE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdverbPlace`: random `word.adverb_place` entry.
    public func adverbPlace(): String {
        return D_WORD_ADVERB_PLACE[nextIndex(D_WORD_ADVERB_PLACE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdverbTimeDefinite`: random `word.adverb_time_definite` entry.
    public func adverbTimeDefinite(): String {
        return D_WORD_ADVERB_TIME_DEFINITE[nextIndex(D_WORD_ADVERB_TIME_DEFINITE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdverbTimeIndefinite`: random `word.adverb_time_indefinite` entry.
    public func adverbTimeIndefinite(): String {
        return D_WORD_ADVERB_TIME_INDEFINITE[nextIndex(D_WORD_ADVERB_TIME_INDEFINITE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdverbFrequencyDefinite`: random `word.adverb_frequency_definite` entry.
    public func adverbFrequencyDefinite(): String {
        return D_WORD_ADVERB_FREQUENCY_DEFINITE[nextIndex(D_WORD_ADVERB_FREQUENCY_DEFINITE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `AdverbFrequencyIndefinite`: random `word.adverb_frequency_indefinite` entry.
    public func adverbFrequencyIndefinite(): String {
        return D_WORD_ADVERB_FREQUENCY_INDEFINITE[nextIndex(D_WORD_ADVERB_FREQUENCY_INDEFINITE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ConnectiveTime`: random `word.connective_time` entry.
    public func connectiveTime(): String {
        return D_WORD_CONNECTIVE_TIME[nextIndex(D_WORD_CONNECTIVE_TIME.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ConnectiveComparative`: random `word.connective_comparative` entry.
    public func connectiveComparative(): String {
        return D_WORD_CONNECTIVE_COMPARATIVE[nextIndex(D_WORD_CONNECTIVE_COMPARATIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ConnectiveComplaint`: random `word.connective_complaint` entry.
    public func connectiveComplaint(): String {
        return D_WORD_CONNECTIVE_COMPLAINT[nextIndex(D_WORD_CONNECTIVE_COMPLAINT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ConnectiveListing`: random `word.connective_listing` entry.
    public func connectiveListing(): String {
        return D_WORD_CONNECTIVE_LISTING[nextIndex(D_WORD_CONNECTIVE_LISTING.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ConnectiveCasual`: random `word.connective_casual` entry.
    public func connectiveCasual(): String {
        return D_WORD_CONNECTIVE_CASUAL[nextIndex(D_WORD_CONNECTIVE_CASUAL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `ConnectiveExamplify`: random `word.connective_examplify` entry.
    public func connectiveExamplify(): String {
        return D_WORD_CONNECTIVE_EXAMPLIFY[nextIndex(D_WORD_CONNECTIVE_EXAMPLIFY.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `Interjection`: random `word.interjection` entry.
    public func interjection(): String {
        return D_WORD_INTERJECTION[nextIndex(D_WORD_INTERJECTION.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `LoremIpsumWord`: random `lorem.word` entry.
    public func loremIpsumWord(): String {
        return D_LOREM_WORD[nextIndex(D_LOREM_WORD.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `NounCommon`: random `word.noun_common` entry.
    public func nounCommon(): String {
        return D_WORD_NOUN_COMMON[nextIndex(D_WORD_NOUN_COMMON.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `NounConcrete`: random `word.noun_concrete` entry.
    public func nounConcrete(): String {
        return D_WORD_NOUN_CONCRETE[nextIndex(D_WORD_NOUN_CONCRETE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `NounAbstract`: random `word.noun_abstract` entry.
    public func nounAbstract(): String {
        return D_WORD_NOUN_ABSTRACT[nextIndex(D_WORD_NOUN_ABSTRACT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `NounCollectivePeople`: random `word.noun_collective_people` entry.
    public func nounCollectivePeople(): String {
        return D_WORD_NOUN_COLLECTIVE_PEOPLE[nextIndex(D_WORD_NOUN_COLLECTIVE_PEOPLE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `NounCollectiveAnimal`: random `word.noun_collective_animal` entry.
    public func nounCollectiveAnimal(): String {
        return D_WORD_NOUN_COLLECTIVE_ANIMAL[nextIndex(D_WORD_NOUN_COLLECTIVE_ANIMAL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `NounCollectiveThing`: random `word.noun_collective_thing` entry.
    public func nounCollectiveThing(): String {
        return D_WORD_NOUN_COLLECTIVE_THING[nextIndex(D_WORD_NOUN_COLLECTIVE_THING.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `NounCountable`: random `word.noun_countable` entry.
    public func nounCountable(): String {
        return D_WORD_NOUN_COUNTABLE[nextIndex(D_WORD_NOUN_COUNTABLE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `NounUncountable`: random `word.noun_uncountable` entry.
    public func nounUncountable(): String {
        return D_WORD_NOUN_UNCOUNTABLE[nextIndex(D_WORD_NOUN_UNCOUNTABLE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `NounDeterminer`: random `word.noun_determiner` entry.
    public func nounDeterminer(): String {
        return D_WORD_NOUN_DETERMINER[nextIndex(D_WORD_NOUN_DETERMINER.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PrepositionSimple`: random `word.preposition_simple` entry.
    public func prepositionSimple(): String {
        return D_WORD_PREPOSITION_SIMPLE[nextIndex(D_WORD_PREPOSITION_SIMPLE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PrepositionDouble`: random `word.preposition_double` entry.
    public func prepositionDouble(): String {
        return D_WORD_PREPOSITION_DOUBLE[nextIndex(D_WORD_PREPOSITION_DOUBLE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PrepositionCompound`: random `word.preposition_compound` entry.
    public func prepositionCompound(): String {
        return D_WORD_PREPOSITION_COMPOUND[nextIndex(D_WORD_PREPOSITION_COMPOUND.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PronounPersonal`: random `word.pronoun_personal` entry.
    public func pronounPersonal(): String {
        return D_WORD_PRONOUN_PERSONAL[nextIndex(D_WORD_PRONOUN_PERSONAL.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PronounObject`: random `word.pronoun_object` entry.
    public func pronounObject(): String {
        return D_WORD_PRONOUN_OBJECT[nextIndex(D_WORD_PRONOUN_OBJECT.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PronounPossessive`: random `word.pronoun_possessive` entry.
    public func pronounPossessive(): String {
        return D_WORD_PRONOUN_POSSESSIVE[nextIndex(D_WORD_PRONOUN_POSSESSIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PronounReflective`: random `word.pronoun_reflective` entry.
    public func pronounReflective(): String {
        return D_WORD_PRONOUN_REFLECTIVE[nextIndex(D_WORD_PRONOUN_REFLECTIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PronounIndefinite`: random `word.pronoun_indefinite` entry.
    public func pronounIndefinite(): String {
        return D_WORD_PRONOUN_INDEFINITE[nextIndex(D_WORD_PRONOUN_INDEFINITE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PronounDemonstrative`: random `word.pronoun_demonstrative` entry.
    public func pronounDemonstrative(): String {
        return D_WORD_PRONOUN_DEMONSTRATIVE[nextIndex(D_WORD_PRONOUN_DEMONSTRATIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PronounInterrogative`: random `word.pronoun_interrogative` entry.
    public func pronounInterrogative(): String {
        return D_WORD_PRONOUN_INTERROGATIVE[nextIndex(D_WORD_PRONOUN_INTERROGATIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `PronounRelative`: random `word.pronoun_relative` entry.
    public func pronounRelative(): String {
        return D_WORD_PRONOUN_RELATIVE[nextIndex(D_WORD_PRONOUN_RELATIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `VerbAction`: random `word.verb_action` entry.
    public func verbAction(): String {
        return D_WORD_VERB_ACTION[nextIndex(D_WORD_VERB_ACTION.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `VerbTransitive`: random `word.verb_transitive` entry.
    public func verbTransitive(): String {
        return D_WORD_VERB_TRANSITIVE[nextIndex(D_WORD_VERB_TRANSITIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `VerbIntransitive`: random `word.verb_intransitive` entry.
    public func verbIntransitive(): String {
        return D_WORD_VERB_INTRANSITIVE[nextIndex(D_WORD_VERB_INTRANSITIVE.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `VerbLinking`: random `word.verb_linking` entry.
    public func verbLinking(): String {
        return D_WORD_VERB_LINKING[nextIndex(D_WORD_VERB_LINKING.size)]
    }
}

extend Faker {
    /// Upstream gofakeit `VerbHelping`: random `word.verb_helping` entry.
    public func verbHelping(): String {
        return D_WORD_VERB_HELPING[nextIndex(D_WORD_VERB_HELPING.size)]
    }
}

