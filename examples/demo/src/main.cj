package demo

import gofakeit4cj.*

main() {
    let f = Faker(42u64)

    println("name        : ${f.name()}")
    println("name(male)  : ${f.nameMale()}")
    println("email       : ${f.email()}")
    println("safeEmail   : ${f.safeEmail()}")
    println("phone       : ${f.phoneFormatted()}")
    println("address     : ${f.address()}")
    println("city/state  : ${f.city()}, ${f.state()} (${f.stateAbbrev()})")
    println("country     : ${f.country()} (${f.countryCode()})")
    println("company     : ${f.company()}")
    println("job         : ${f.job()}")
    println("product     : ${f.productName()} / ${f.productCategory()}")
    println("url         : ${f.url()}")
    println("ipv4        : ${f.ipv4Address()}")
    println("ipv6        : ${f.ipv6Address()}")
    println("mac         : ${f.macAddress()}")
    println("uuid        : ${f.uuid()}")
    println("color       : ${f.color()} ${f.hexColor()} ${f.rgbColorString()}")
    println("date        : ${f.date()}")
    println("datetime    : ${f.dateTime()}")
    println("dateRange   : ${f.dateRange("2026-01-01", "2026-12-31")}")
    println("sentence    : ${f.sentence(wordCount: 8)}")
    println("question    : ${f.question()}")
    println("quote       : ${f.quoteText()}")
    println("creditCard  : ${f.creditCardType()} ${f.creditCardNumber()} exp ${f.creditCardExp()} cvv ${f.creditCardCvv()}")
    println("password    : ${f.password(length: 16)}")
    println("userAgent   : ${f.userAgent()}")
}
