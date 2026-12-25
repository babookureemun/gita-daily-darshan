import Foundation

public struct VerseID: Codable, Hashable, Sendable, Identifiable, CustomStringConvertible {
    public let chapter: Int
    public let verse: Int
    public init(chapter: Int, verse: Int) { self.chapter = chapter; self.verse = verse }
    public var id: String { description }
    public var description: String { "\(chapter).\(verse)" }
}

public enum GitaCycle {
    public static let counts = [47,72,43,42,29,47,30,28,34,42,55,20,35,27,20,24,28,78]
    public static let names = ["Arjuna Vishada Yoga","Sankhya Yoga","Karma Yoga","Jnana Karma Sanyasa Yoga","Karma Sanyasa Yoga","Dhyana Yoga","Jnana Vijnana Yoga","Akshara Brahma Yoga","Raja Vidya Raja Guhya Yoga","Vibhuti Yoga","Vishvarupa Darshana Yoga","Bhakti Yoga","Kshetra Kshetrajna Vibhaga Yoga","Gunatraya Vibhaga Yoga","Purushottama Yoga","Daivasura Sampad Vibhaga Yoga","Shraddhatraya Vibhaga Yoga","Moksha Sanyasa Yoga"]
    public static let total = counts.reduce(0,+)
    public static let zone = TimeZone(identifier: "America/Toronto")!
    public static let allIDs = counts.enumerated().flatMap { c,n in (1...n).map { VerseID(chapter:c+1,verse:$0) } }
    public static func isValid(_ id: VerseID) -> Bool {
        (1...counts.count).contains(id.chapter) && (1...counts[id.chapter-1]).contains(id.verse)
    }
    public static func chapterName(_ id: VerseID) -> String { isValid(id) ? names[id.chapter-1] : "Unknown chapter" }
    public static func calendar(_ zone: TimeZone = GitaCycle.zone) -> Calendar {
        var c = Calendar(identifier: .gregorian); c.timeZone = zone; return c
    }
    public static func dayNumber(_ date: Date, zone: TimeZone = GitaCycle.zone) -> Int {
        let local = calendar(zone).dateComponents([.year,.month,.day], from:date)
        let utc = calendar(TimeZone(secondsFromGMT:0)!)
        let civil = utc.date(from:local)!
        let epoch = utc.date(from:DateComponents(year:1970,month:1,day:1))!
        return utc.dateComponents([.day],from:epoch,to:civil).day!
    }
    public static func id(forDay day: Int) -> VerseID {
        let index = ((day % total) + total) % total
        return allIDs[index]
    }
    public static func id(on date: Date, zone: TimeZone = GitaCycle.zone) -> VerseID { id(forDay:dayNumber(date,zone:zone)) }
    public static func nextMidnight(after date: Date, zone: TimeZone = GitaCycle.zone) -> Date {
        let c = calendar(zone)
        return c.date(byAdding:.day,value:1,to:c.startOfDay(for:date))!
    }
    public static func civilDate(_ date: Date, zone: TimeZone = GitaCycle.zone) -> String {
        let f=DateFormatter(); f.calendar=calendar(zone); f.timeZone=zone; f.locale=Locale(identifier:"en_US_POSIX"); f.dateFormat="yyyy-MM-dd"; return f.string(from:date)
    }
}

public struct VerseRecord: Codable, Sendable {
    public let id: VerseID
    public let text: String
    public let attribution: String
    public let kind: String
    public init(id:VerseID,text:String,attribution:String,kind:String) { self.id=id; self.text=text; self.attribution=attribution; self.kind=kind }
}

public enum ContentError: Error { case invalidCatalog, invalidCalendar }
public struct VerseCatalog: Codable, Sendable {
    public let version: String
    public let status: String
    public let records: [VerseRecord]
    public init(version:String,status:String,records:[VerseRecord]) { self.version=version;self.status=status;self.records=records }
    public var isComplete: Bool { status == "approved" && records.count == GitaCycle.total }
    public func validated() throws -> Self {
        guard ["prototype","approved"].contains(status),
              Set(records.map(\.id)).count == records.count,
              records.allSatisfy({GitaCycle.isValid($0.id) && !$0.text.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty && !$0.attribution.isEmpty && ["meaning","translation"].contains($0.kind)}),
              status != "approved" || Set(records.map(\.id)) == Set(GitaCycle.allIDs),
              status != "approved" || records.allSatisfy({$0.kind == "translation"})
        else { throw ContentError.invalidCatalog }; return self
    }
    public func record(_ id: VerseID) -> VerseRecord? { records.first{$0.id == id} }
    public static let empty = VerseCatalog(version:"unavailable",status:"prototype",records:[])
}

public struct Observance: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let theme: String
    public let priority: Int
    public let start: String
    public let end: String
    public let feature: VerseID?
    public init(id:String,title:String,theme:String,priority:Int,start:String,end:String,feature:VerseID?) {
        self.id=id;self.title=title;self.theme=theme;self.priority=priority;self.start=start;self.end=end;self.feature=feature
    }
}
public struct DevotionalCalendar: Codable, Sendable {
    public let version: String
    public let authority: String
    public let city: String
    public let zone: String
    public let approved: Bool
    public let validFrom: String?
    public let validThrough: String?
    public let events: [Observance]
    public init(version:String,authority:String,city:String,zone:String,approved:Bool,validFrom:String?,validThrough:String?,events:[Observance]) {
        self.version=version;self.authority=authority;self.city=city;self.zone=zone;self.approved=approved;self.validFrom=validFrom;self.validThrough=validThrough;self.events=events
    }
    public static let empty = DevotionalCalendar(version:"pending",authority:"Not yet approved",city:"Oakville / Toronto",zone:"America/Toronto",approved:false,validFrom:nil,validThrough:nil,events:[])
    public func validated() throws -> Self {
        func validDate(_ s: String) -> Bool {
            let f=DateFormatter(); f.locale=Locale(identifier:"en_US_POSIX"); f.calendar=GitaCycle.calendar(TimeZone(secondsFromGMT:0)!); f.timeZone=TimeZone(secondsFromGMT:0); f.dateFormat="yyyy-MM-dd"; f.isLenient=false
            return f.date(from:s).map{f.string(from:$0)==s} ?? false
        }
        guard zone == GitaCycle.zone.identifier,
              (approved || events.isEmpty),
              Set(events.map(\.id)).count == events.count,
              events.allSatisfy({validDate($0.start) && validDate($0.end) && $0.start <= $0.end && ($0.feature.map{GitaCycle.isValid($0)} ?? true) && ($0.theme != "kartik" || $0.feature == nil)})
        else { throw ContentError.invalidCalendar }
        if approved {
            guard let from=validFrom, let through=validThrough, validDate(from), validDate(through), from<=through, !authority.isEmpty,
                  events.allSatisfy({$0.start>=from && $0.end<=through}) else { throw ContentError.invalidCalendar }
        }
        return self
    }
    public func isCovered(_ day: String) -> Bool {
        guard approved, let from=validFrom,let through=validThrough else {return false}
        return from<=day && day<=through
    }
    public func active(_ day: String) -> [Observance] {
        guard isCovered(day) else {return []}
        return events.filter{$0.start<=day && day<=$0.end}.sorted{ a,b in a.priority == b.priority ? a.id < b.id : a.priority > b.priority }
    }
}

public enum PreviewTheme: String, CaseIterable, Identifiable, Sendable {
    case normal="Ordinary day", kartik="Kartik / Damodar", janmashtami="Janmashtami"
    public var id: String {rawValue}
}
public struct DailyDarshan: Sendable {
    public let date: Date
    public let civilDate: String
    public let id: VerseID
    public let verse: VerseRecord?
    public let tomorrow: VerseID
    public let kartik: Bool
    public let featured: Observance?
    public let special: VerseRecord?
    public let calendarCovered: Bool
    public let preview: Bool
    public let contentVersion: String
    public var headline: String { featured?.title ?? (kartik ? "Shri Damodar • Kartik Maas" : "Bhagavad Gita") }
    public static func resolve(date:Date,catalog:VerseCatalog,calendar:DevotionalCalendar,preview:PreviewTheme?=nil) -> Self {
        let day=GitaCycle.civilDate(date), id=GitaCycle.id(on:date)
        let active=calendar.active(day)
        let kartik=preview.map{$0 == .kartik} ?? active.contains{$0.theme=="kartik"}
        let featured: Observance?
        if let preview {
            featured = preview == .janmashtami ? Observance(id:"preview",title:"Shri Krishna Janmashtami",theme:"janmashtami",priority:100,start:day,end:day,feature:VerseID(chapter:4,verse:8)) : nil
        } else { featured=active.first{$0.theme != "kartik"} }
        return Self(date:date,civilDate:day,id:id,verse:catalog.record(id),tomorrow:GitaCycle.id(forDay:GitaCycle.dayNumber(date)+1),kartik:kartik,featured:featured,special:featured.flatMap{$0.feature}.flatMap{catalog.record($0)},calendarCovered:calendar.isCovered(day),preview:preview != nil,contentVersion:catalog.version)
    }
}

public enum BundledData {
    public static func load(bundle:Bundle = .main) -> (VerseCatalog,DevotionalCalendar) {
        let decoder=JSONDecoder()
        func read<T:Decodable>(_ name:String,_ type:T.Type) throws -> T {
            guard let url=bundle.url(forResource:name,withExtension:"json") else {throw ContentError.invalidCatalog}
            return try decoder.decode(type,from:Data(contentsOf:url))
        }
        let verses=(try? read("verses",VerseCatalog.self).validated()) ?? .empty
        let calendar=(try? read("calendar",DevotionalCalendar.self).validated()) ?? .empty
        return (verses,calendar)
    }
}
