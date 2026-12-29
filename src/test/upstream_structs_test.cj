package gofakeit4cj.test

import gofakeit4cj.*

import std.unittest.*
import std.unittest.testmacro.*

// Coverage and behaviour tests for upstream_structs.cj (*Info record mirrors).
@Test
class UpstreamStructsTest {
    @TestCase
    func testAddressAndJobStructs(): Unit {
        let f = Faker(6001)
        for (_ in 0..40) {
            let a = f.addressInfo()
            @Assert(a.address.size > 0)
            @Assert(a.street.size > 0)
            @Assert(a.city.size > 0)
            @Assert(a.state.size > 0)
            @Expect(a.zip.size, 5)
            @Assert(a.country.size > 0)
            @Assert(a.latitude >= -90.0 && a.latitude < 90.0)
            @Assert(a.longitude >= -180.0 && a.longitude < 180.0)
            let j = f.jobInfo()
            @Assert(j.company.size > 0)
            @Assert(j.title.size > 0)
            @Assert(j.descriptor.size > 0)
            @Assert(j.level.size > 0)
        }
    }

    @TestCase
    func testContactCreditCardAndPerson(): Unit {
        let f = Faker(6002)
        for (_ in 0..30) {
            let c = f.contact()
            @Assert(c.phone.size > 0)
            @Assert(c.email.split("@").size == 2)
            let cc = f.creditCard()
            @Assert(cc.cardType.size > 0)
            @Assert(creditCardLuhnValid(cc.number))
            @Assert(cc.number.size >= 12 && cc.number.size <= 19)
            @Expect(cc.exp.size, 5)
            @Assert(cc.cvv.size == 3 || cc.cvv.size == 4)
            let p = f.person()
            @Assert(p.firstName.size > 0)
            @Assert(p.lastName.size > 0)
            @Assert(p.gender == "male" || p.gender == "female")
            @Assert(p.age >= 0 && p.age <= 100)
            @Expect(p.ssn.size, 9)
            @Assert(p.hobby.size > 0)
            @Assert(p.job.title.size > 0)
            @Assert(p.address.city.size > 0)
            @Assert(p.contact.phone.size > 0)
            @Assert(creditCardLuhnValid(p.creditCard.number))
            @Assert(p.creditCard.number.size >= 12 && p.creditCard.number.size <= 19)
        }
    }

    @TestCase
    func testMediaAndCommerceStructs(): Unit {
        let f = Faker(6003)
        for (_ in 0..30) {
            let b = f.book()
            @Assert(b.title.size > 0 && b.author.size > 0 && b.genre.size > 0)
            let car = f.car()
            @Assert(car.carType.size > 0 && car.fuel.size > 0 && car.transmission.size > 0)
            @Assert(car.brand.size > 0 && car.model.size > 0)
            @Assert(car.year >= 1970 && car.year <= 2037)
            let m = f.movie()
            @Assert(m.name.size > 0 && m.genre.size > 0)
            let s = f.song()
            @Assert(s.name.size > 0 && s.artist.size > 0 && s.genre.size > 0)
            let al = f.album()
            @Assert(al.name.size > 0 && al.genre.size > 0 && al.label.size > 0)
            let cur = f.currency()
            @Expect(cur.short.size, 3)
            @Assert(cur.long.size > 3)
            let p = f.product()
            @Assert(p.name.size > 0 && p.description.size > 0)
            @Assert(p.categories.size >= 1 && p.categories.size <= 4)
            @Assert(p.price >= 3.0 && p.price < 100.0)
            @Assert(p.features.size >= 1 && p.features.size <= 5)
            @Assert(p.color.size > 0 && p.material.size > 0 && p.dimension.size > 0)
            @Assert(p.useCase.size > 0 && p.benefit.size > 0 && p.suffix.size > 0)
            @Expect(p.upc.size, 12)
            @Assert(p.audience.size >= 1 && p.audience.size <= 2)
            @Assert(f.school().size > 0)
        }
    }
}
