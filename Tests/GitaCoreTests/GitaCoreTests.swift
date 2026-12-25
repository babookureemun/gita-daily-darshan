import XCTest
@testable import GitaCore
final class GitaCoreTests: XCTestCase {
    func testAll701AndBoundaries() {
        XCTAssertEqual(GitaCycle.total,701)
        XCTAssertEqual(Set((0..<701).map{GitaCycle.id(forDay:$0)}).count,701)
        let cases=[(0,1,1),(488,12,20),(489,13,1),(523,13,35),(524,14,1),(700,18,78),(701,1,1),(-1,18,78)]
        for (d,c,v) in cases { XCTAssertEqual(GitaCycle.id(forDay:d),VerseID(chapter:c,verse:v)) }
    }
    func testTorontoDST() {
        let c=GitaCycle.calendar()
        for (m,d) in [(3,14),(11,7)] {
            let a=c.date(from:DateComponents(year:2027,month:m,day:d,hour:0))!
            let b=GitaCycle.nextMidnight(after:a)
            XCTAssertEqual(GitaCycle.dayNumber(b)-GitaCycle.dayNumber(a),1)
        }
    }
    func testKartikDoesNotOverrideDaily() throws {
        let day="2027-11-03"
        let events=[Observance(id:"kartik",title:"Kartik Maas",theme:"kartik",priority:1,start:"2027-11-01",end:"2027-11-30",feature:nil),Observance(id:"festival",title:"Synthetic test festival",theme:"festival",priority:100,start:day,end:day,feature:VerseID(chapter:4,verse:8))]
        let calendar=try DevotionalCalendar(version:"test",authority:"Synthetic test only",city:"Oakville",zone:"America/Toronto",approved:true,validFrom:"2027-11-01",validThrough:"2027-11-30",events:events).validated()
        let date=GitaCycle.calendar().date(from:DateComponents(year:2027,month:11,day:3,hour:12))!
        let model=DailyDarshan.resolve(date:date,catalog:.empty,calendar:calendar)
        XCTAssertEqual(model.id,GitaCycle.id(on:date))
        XCTAssertTrue(model.kartik)
        XCTAssertEqual(model.featured?.id,"festival")
        XCTAssertTrue(model.calendarCovered)
    }
    func testUnapprovedCalendarNeverInventsDates() {
        let model=DailyDarshan.resolve(date:Date(),catalog:.empty,calendar:.empty)
        XCTAssertFalse(model.kartik);XCTAssertNil(model.featured);XCTAssertFalse(model.calendarCovered)
    }
    func testDuplicateAndIncompleteApprovedCatalogRejected() {
        let v=VerseRecord(id:VerseID(chapter:1,verse:1),text:"Sample",attribution:"Test",kind:"translation")
        XCTAssertThrowsError(try VerseCatalog(version:"test",status:"prototype",records:[v,v]).validated())
        XCTAssertThrowsError(try VerseCatalog(version:"test",status:"approved",records:[v]).validated())
    }
}
