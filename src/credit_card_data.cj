package gofakeit4cj

import std.collection.HashMap

// Credit card prefixes, gaps and lengths copied from upstream data/payment.go
// (map CreditCards). Source: brianvoe/gofakeit (MIT License; see NOTICE).

class CreditCardSpec {
    let display: String
    let patterns: Array<UInt64>
    let gaps: Array<UInt64>
    let lengths: Array<UInt64>
    let codeName: String
    let codeSize: Int64

    init(display: String, patterns: Array<UInt64>, gaps: Array<UInt64>, lengths: Array<UInt64>, codeName: String, codeSize: Int64) {
        this.display = display
        this.patterns = patterns
        this.gaps = gaps
        this.lengths = lengths
        this.codeName = codeName
        this.codeSize = codeSize
    }
}

var creditCardSpecCache: ?HashMap<String, CreditCardSpec> = None

func creditCardSpecTable(): HashMap<String, CreditCardSpec> {
    match (creditCardSpecCache) {
        case Some(table) => return table
        case None =>
            let table = HashMap<String, CreditCardSpec>()
            table.add("visa", CreditCardSpec("Visa", [4u64], [4u64, 8u64, 12u64], [16u64], "CVV", 3))
            table.add("mastercard", CreditCardSpec("Mastercard", [51u64, 55u64, 2221u64, 2229u64, 223u64, 229u64, 23u64, 26u64, 270u64, 271u64, 2720u64], [4u64, 8u64, 12u64], [16u64], "CVC", 3))
            table.add("american-express", CreditCardSpec("American Express", [34u64, 37u64], [4u64, 10u64], [15u64], "CID", 4))
            table.add("diners-club", CreditCardSpec("Diners Club", [300u64, 305u64, 36u64, 38u64, 39u64], [4u64, 10u64], [14u64, 16u64, 19u64], "CVV", 3))
            table.add("discover", CreditCardSpec("Discover", [6011u64, 644u64, 649u64, 65u64], [4u64, 8u64, 12u64], [16u64, 19u64], "CID", 3))
            table.add("jcb", CreditCardSpec("JCB", [2131u64, 1800u64, 3528u64, 3589u64], [4u64, 8u64, 12u64], [16u64, 17u64, 18u64, 19u64], "CVV", 3))
            table.add("unionpay", CreditCardSpec("UnionPay", [620u64, 624u64, 626u64, 62100u64, 62182u64, 62184u64, 62187u64, 62185u64, 62197u64, 62200u64, 62205u64, 622010u64, 622999u64, 622018u64, 622019u64, 62207u64, 62209u64, 622126u64, 622925u64, 623u64, 6270u64, 6272u64, 6276u64, 627700u64, 627779u64, 627781u64, 627799u64, 6282u64, 6289u64, 6291u64, 6292u64, 810u64, 8110u64, 8131u64, 8132u64, 8151u64, 8152u64, 8163u64, 8164u64, 817u64], [4u64, 8u64, 12u64], [14u64, 15u64, 16u64, 17u64, 18u64, 19u64], "CVN", 3))
            table.add("maestro", CreditCardSpec("Maestro", [493698u64, 500000u64, 506698u64, 506779u64, 508999u64, 56u64, 59u64, 6u64, 63u64, 67u64], [4u64, 8u64, 12u64], [12u64, 13u64, 14u64, 15u64, 16u64, 17u64, 18u64, 19u64], "CVC", 3))
            table.add("elo", CreditCardSpec("Elo", [401178u64, 401179u64, 438935u64, 457631u64, 457632u64, 431274u64, 451416u64, 457393u64, 504175u64, 506699u64, 506778u64, 509000u64, 509999u64, 627780u64, 636297u64, 636368u64, 650031u64, 650033u64, 650035u64, 650051u64, 650405u64, 650439u64, 650485u64, 650538u64, 650541u64, 650598u64, 650700u64, 650718u64, 650720u64, 650727u64, 650901u64, 650978u64, 651652u64, 651679u64, 655000u64, 655019u64, 655021u64], [4u64, 8u64, 12u64], [16u64], "CVE", 3))
            table.add("mir", CreditCardSpec("Mir", [2200u64, 2204u64], [4u64, 8u64, 12u64], [16u64, 17u64, 18u64, 19u64], "CVP2", 3))
            table.add("hiper", CreditCardSpec("Hiper", [637095u64, 637568u64, 637599u64, 637609u64, 637612u64], [4u64, 8u64, 12u64], [16u64], "CVC", 3))
            table.add("hipercard", CreditCardSpec("Hipercard", [606282u64], [4u64, 8u64, 12u64], [16u64], "CVC", 3))
            creditCardSpecCache = Some(table)
            return table
    }
}

/// Finds a card by its key, such as "american-express", or by the display name
/// returned by [Faker.creditCardType], such as "American Express".
func creditCardSpecByType(ccType: String): ?CreditCardSpec {
    let table = creditCardSpecTable()
    match (table.get(ccType)) {
        case Some(spec) => return Some(spec)
        case None => ()
    }
    return table.get(ccType.toAsciiLower().replace(" ", "-"))
}

func creditCardFormatValue(value: UInt64, targetLen: Int64): String {
    let text = value.toString()
    if (text.size >= targetLen) {
        return text
    }
    let sb = StringBuilder(targetLen)
    for (_ in 0..(targetLen - text.size)) {
        sb.append("0")
    }
    sb.append(text)
    return sb.toString()
}

func creditCardLuhnValid(cardNumber: String): Bool {
    let table: Array<Int64> = [0, 2, 4, 6, 8, 1, 3, 5, 7, 9]
    let odd = cardNumber.size % 2
    var sum = 0
    var i = 0
    for (c in cardNumber.runes()) {
        if (c < r'0' || c > r'9') {
            return false
        }
        let digit = Int64(UInt32(c) - UInt32(r'0'))
        if (i % 2 == odd) {
            sum = sum + table[digit]
        } else {
            sum = sum + digit
        }
        i = i + 1
    }
    return sum % 10 == 0
}
