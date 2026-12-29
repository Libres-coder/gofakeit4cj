package gofakeit4cj

import std.collection.ArrayList

// Upstream gofakeit *Info struct mirrors and their constructors (batch 4).
// Upstream: brianvoe/gofakeit (MIT License; see NOTICE).

/// Mirrors upstream `AddressInfo`.
public class AddressInfo {
    public let address: String
    public let street: String
    public let unit: String
    public let city: String
    public let state: String
    public let zip: String
    public let country: String
    public let latitude: Float64
    public let longitude: Float64

    public init(address: String, street: String, unit: String, city: String, state: String, zip: String, country: String, latitude: Float64, longitude: Float64) {
        this.address = address
        this.street = street
        this.unit = unit
        this.city = city
        this.state = state
        this.zip = zip
        this.country = country
        this.latitude = latitude
        this.longitude = longitude
    }
}

/// Mirrors upstream `JobInfo`.
public class JobInfo {
    public let company: String
    public let title: String
    public let descriptor: String
    public let level: String

    public init(company: String, title: String, descriptor: String, level: String) {
        this.company = company
        this.title = title
        this.descriptor = descriptor
        this.level = level
    }
}

/// Mirrors upstream `CreditCardInfo`.
public class CreditCardInfo {
    public let cardType: String
    public let number: String
    public let exp: String
    public let cvv: String

    public init(cardType: String, number: String, exp: String, cvv: String) {
        this.cardType = cardType
        this.number = number
        this.exp = exp
        this.cvv = cvv
    }
}

/// Mirrors upstream `ContactInfo`.
public class ContactInfo {
    public let phone: String
    public let email: String

    public init(phone: String, email: String) {
        this.phone = phone
        this.email = email
    }
}

/// Mirrors upstream `PersonInfo`.
public class PersonInfo {
    public let firstName: String
    public let lastName: String
    public let gender: String
    public let age: Int64
    public let ssn: String
    public let hobby: String
    public let job: JobInfo
    public let address: AddressInfo
    public let contact: ContactInfo
    public let creditCard: CreditCardInfo

    public init(firstName: String, lastName: String, gender: String, age: Int64, ssn: String, hobby: String, job: JobInfo, address: AddressInfo, contact: ContactInfo, creditCard: CreditCardInfo) {
        this.firstName = firstName
        this.lastName = lastName
        this.gender = gender
        this.age = age
        this.ssn = ssn
        this.hobby = hobby
        this.job = job
        this.address = address
        this.contact = contact
        this.creditCard = creditCard
    }
}

/// Mirrors upstream `BookInfo`.
public class BookInfo {
    public let title: String
    public let author: String
    public let genre: String

    public init(title: String, author: String, genre: String) {
        this.title = title
        this.author = author
        this.genre = genre
    }
}

/// Mirrors upstream `CarInfo`.
public class CarInfo {
    public let carType: String
    public let fuel: String
    public let transmission: String
    public let brand: String
    public let model: String
    public let year: Int64

    public init(carType: String, fuel: String, transmission: String, brand: String, model: String, year: Int64) {
        this.carType = carType
        this.fuel = fuel
        this.transmission = transmission
        this.brand = brand
        this.model = model
        this.year = year
    }
}

/// Mirrors upstream `MovieInfo`.
public class MovieInfo {
    public let name: String
    public let genre: String

    public init(name: String, genre: String) {
        this.name = name
        this.genre = genre
    }
}

/// Mirrors upstream `SongInfo`.
public class SongInfo {
    public let name: String
    public let artist: String
    public let genre: String

    public init(name: String, artist: String, genre: String) {
        this.name = name
        this.artist = artist
        this.genre = genre
    }
}

/// Mirrors upstream `AlbumInfo`.
public class AlbumInfo {
    public let name: String
    public let genre: String
    public let label: String

    public init(name: String, genre: String, label: String) {
        this.name = name
        this.genre = genre
        this.label = label
    }
}

/// Mirrors upstream `CurrencyInfo`.
public class CurrencyInfo {
    public let short: String
    public let long: String

    public init(short: String, long: String) {
        this.short = short
        this.long = long
    }
}

/// Mirrors upstream `ProductInfo`.
public class ProductInfo {
    public let name: String
    public let description: String
    public let categories: Array<String>
    public let price: Float64
    public let features: Array<String>
    public let color: String
    public let material: String
    public let upc: String
    public let audience: Array<String>
    public let dimension: String
    public let useCase: String
    public let benefit: String
    public let suffix: String

    public init(name: String, description: String, categories: Array<String>, price: Float64, features: Array<String>, color: String, material: String, upc: String, audience: Array<String>, dimension: String, useCase: String, benefit: String, suffix: String) {
        this.name = name
        this.description = description
        this.categories = categories
        this.price = price
        this.features = features
        this.color = color
        this.material = material
        this.upc = upc
        this.audience = audience
        this.dimension = dimension
        this.useCase = useCase
        this.benefit = benefit
        this.suffix = suffix
    }
}

extend Faker {
    /// Upstream `Address` (struct form): full AddressInfo record.
    public func addressInfo(): AddressInfo {
        let streetValue = street()
        let cityValue = city()
        let stateValue = state()
        let zipValue = zip()
        var unitField = ""
        var unitStr = ""
        if (number(1, 10) <= 3) {
            unitField = unit()
            unitStr = ", ${unitField}"
        }
        let addressValue = "${streetValue}${unitStr}, ${cityValue}, ${stateValue} ${zipValue}"
        return AddressInfo(addressValue, streetValue, unitField, cityValue, stateValue, zipValue, country(), latitude(), longitude())
    }

    /// Upstream `Job` (struct form): full JobInfo record.
    public func jobInfo(): JobInfo {
        return JobInfo(company(), jobTitle(), jobDescriptor(), jobLevel())
    }

    /// Upstream `CreditCard`: full CreditCardInfo record.
    public func creditCard(): CreditCardInfo {
        let cardKey = randomString(D_CREDIT_CARD_TYPES)
        let spec = creditCardSpecTable()[cardKey]
        let cvv = digitN(spec.codeSize)
        let number = creditCardNumber(CreditCardOptions(types: [cardKey]))
        let exp = creditCardExp()
        return CreditCardInfo(spec.display, number, exp, cvv)
    }

    /// Upstream `Contact`: phone + email record.
    public func contact(): ContactInfo {
        return ContactInfo(phone(), email())
    }

    /// Upstream `Person`: full PersonInfo record (with nested job/address/contact/card).
    public func person(): PersonInfo {
        return PersonInfo(firstName(), lastName(), gender(), age(), ssn(), hobby(), jobInfo(), addressInfo(), contact(), creditCard())
    }

    /// Upstream `Book`: book title/author/genre record.
    public func book(): BookInfo {
        return BookInfo(bookTitle(), bookAuthor(), bookGenre())
    }

    /// Upstream `Car`: car type/fuel/transmission/brand/model/year record.
    public func car(): CarInfo {
        return CarInfo(carType(), carFuelType(), carTransmissionType(), carMaker(), carModel(), year())
    }

    /// Upstream `Movie`: movie name/genre record.
    public func movie(): MovieInfo {
        return MovieInfo(movieName(), movieGenre())
    }

    /// Upstream `Song`: song name/artist/genre record.
    public func song(): SongInfo {
        return SongInfo(songName(), songArtist(), songGenre())
    }

    /// Upstream `Album`: album name/genre/label record.
    public func album(): AlbumInfo {
        return AlbumInfo(albumName(), albumGenre(), albumLabel())
    }

    /// Upstream `Currency`: aligned short code + long name pair.
    public func currency(): CurrencyInfo {
        let index = nextIndex(D_CURRENCY_SHORT.size)
        return CurrencyInfo(D_CURRENCY_SHORT[index], D_CURRENCY_LONG[index])
    }

    /// Upstream `Product`: random product record with weighted category count and features.
    public func product(): ProductInfo {
        let categories = ArrayList<String>()
        let categoryCount = weighted([1, 2, 3, 4], [1.0, 4.0, 3.0, 4.0])
        for (_ in 0..categoryCount) {
            categories.add(productCategory())
        }
        let features = ArrayList<String>()
        let featureCount = number(1, 5)
        for (_ in 0..featureCount) {
            features.add(productFeature())
        }
        return ProductInfo(productName(), productDescription(), categories.toArray(), price(3.0, 100.0), features.toArray(), safeColor(), productMaterial(), productUPC(), productAudience(), productDimension(), productUseCase(), productBenefit(), productSuffix())
    }

    /// Upstream `School`: "<name> <isPrivate> <type>" school string.
    public func school(): String {
        let nameValue = D_SCHOOL_NAME[nextIndex(D_SCHOOL_NAME.size)]
        let privateValue = D_SCHOOL_ISPRIVATE[nextIndex(D_SCHOOL_ISPRIVATE.size)]
        let typeValue = D_SCHOOL_TYPE[nextIndex(D_SCHOOL_TYPE.size)]
        return "${nameValue} ${privateValue} ${typeValue}"
    }
}
