import WidgetKit
import SwiftUI
import AppIntents
import UIKit

struct GitaEntry: TimelineEntry {
    let date:Date;let model:DailyDarshan;let size:CGSize;let family:WidgetFamily
}
struct GitaProvider: TimelineProvider {
    private func entry(_ date:Date,_ context:Context)->GitaEntry {
        let (catalog,calendar)=BundledData.load()
        return GitaEntry(date:date,model:DailyDarshan.resolve(date:date,catalog:catalog,calendar:calendar),size:context.displaySize,family:context.family)
    }
    func placeholder(in context:Context)->GitaEntry {entry(Date(),context)}
    func getSnapshot(in context:Context,completion:@escaping(GitaEntry)->Void) {completion(entry(Date(),context))}
    func getTimeline(in context:Context,completion:@escaping(Timeline<GitaEntry>)->Void) {
        let now=Date(),cal=GitaCycle.calendar()
        let dates=[now]+(0..<7).compactMap{cal.date(byAdding:.day,value:$0,to:GitaCycle.nextMidnight(after:now))}
        completion(Timeline(entries:dates.map{entry($0,context)},policy:.after(dates.last!)))
    }
}

struct NextGitaPage: AppIntent {
    static var title:LocalizedStringResource = "Next verse part"
    static var openAppWhenRun=false
    @Parameter(title:"Page key") var key:String
    @Parameter(title:"Page count") var count:Int
    init() {}
    init(key:String,count:Int) {self.key=key;self.count=count}
    func perform() async throws -> some IntentResult {
        if count>0 && count<1000 && key.hasPrefix("gita.page.") {
            let store=UserDefaults.standard
            store.set((max(0,store.integer(forKey:key))+1)%count,forKey:key)
        }
        return .result()
    }
}

enum WidgetPager {
    static func pages(_ text:String,width:CGFloat,height:CGFloat,fontSize:CGFloat)->[String]? {
        guard width>15,height>20 else {return nil}
        let font=UIFont.systemFont(ofSize:fontSize)
        func fits(_ s:String)->Bool {
            let r=(s as NSString).boundingRect(with:CGSize(width:width,height:10000),options:[.usesLineFragmentOrigin,.usesFontLeading],attributes:[.font:font],context:nil)
            return ceil(r.height)<=height
        }
        let words=text.split(whereSeparator:{$0.isWhitespace}).map(String.init)
        var result:[String]=[],index=0
        while index<words.count {
            var end=index
            while end<words.count && fits(words[index...end].joined(separator:" ")) {end+=1}
            guard end>index else {return nil}
            if end<words.count && end-index>3 {
                let half=index+(end-index)/2
                if let clause=(half..<end).last(where:{words[$0].last.map{",;.:!?".contains($0)} ?? false}) {end=clause+1}
            }
            result.append(words[index..<end].joined(separator:" "));index=end
        }
        return result.isEmpty ? nil : result
    }
}
struct GitaWidgetView:View {
    let entry:GitaEntry
    var model:DailyDarshan {entry.model}
    var body:some View {
        Group {
            switch entry.family {
            case .accessoryCircular:
                VStack(spacing:1) {Image(systemName:"flame");Text(model.id.description).font(.caption2.bold())}
                .accessibilityLabel("Gita \(model.id.description)")
            case .accessoryRectangular:
                VStack(alignment:.leading) {Text("Gita \(model.id.description)").bold();Text(model.kartik ? "Shri Damodar" : (model.featured?.title ?? GitaCycle.chapterName(model.id))).font(.caption2).lineLimit(1)}
            case .accessoryInline:
                Label("Gita \(model.id.description) · \(model.kartik ? "Kartik" : "Daily verse")",systemImage:"flame")
            case .systemSmall: small
            default: full
            }
        }.containerBackground(for:.widget) {
            if entry.family == .accessoryCircular || entry.family == .accessoryRectangular || entry.family == .accessoryInline {
                Color.clear
            } else {
                LinearGradient(colors:model.kartik ? [Color(red:0.45,green:0.16,blue:0.09),Color(red:0.12,green:0.19,blue:0.24)] : [Color(red:0.10,green:0.24,blue:0.28),Color(red:0.11,green:0.17,blue:0.24)],startPoint:.topLeading,endPoint:.bottomTrailing)
            }
        }
    }
    var small:some View {
        VStack(alignment:.leading,spacing:5) {
            Label(model.kartik ? "Damodar" : "Gita",systemImage:"flame.fill").font(.caption.weight(.semibold)).foregroundStyle(.orange)
            Spacer()
            Text(model.id.description).font(.system(size:35,weight:.light,design:.serif))
            Text("Chapter \(model.id.chapter) · Verse \(model.id.verse)").font(.caption2)
            if model.featured != nil {Text(model.featured!.title).font(.caption2).lineLimit(1)}
        }.foregroundStyle(.white).frame(maxWidth:.infinity,alignment:.leading)
    }
    var full:some View {
        VStack(alignment:.leading,spacing:4) {
            HStack {
                Text(model.headline).font(.caption.weight(.semibold)).foregroundStyle(.orange).lineLimit(1)
                Spacer(minLength:4)
                Text(model.id.description).font(.headline.monospacedDigit())
            }
            if model.kartik && model.featured != nil {Text("Kartik · Shri Damodar").font(.caption2).foregroundStyle(.orange)}
            if entry.family == .systemLarge {
                Text(GitaCycle.chapterName(model.id)).font(.caption).foregroundStyle(.white.opacity(0.75))
            }
            GeometryReader { proxy in
                let bounds=CGSize(width:min(proxy.size.width,entry.size.width),height:min(proxy.size.height,entry.size.height))
                if let verse=model.verse {
                    ViewThatFits(in:.vertical) {
                        verseText(verse.text,size:entry.family == .systemLarge ? 20 : 16)
                        verseText(verse.text,size:entry.family == .systemLarge ? 17 : 14)
                        verseText(verse.text,size:12)
                        overflow(text:verse.text,bounds:bounds)
                    }.frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.topLeading)
                } else {
                    Text("Verse text pending").font(.caption).foregroundStyle(.white.opacity(0.85))
                }
            }
            HStack {
                ProgressView(value:Double(model.id.verse),total:Double(GitaCycle.counts[model.id.chapter-1])).tint(.orange)
                Text(model.verse?.kind == "meaning" ? "Meaning" : "\(model.id.verse)/\(GitaCycle.counts[model.id.chapter-1])").font(.caption2)
            }
            if entry.family == .systemLarge {Text("Tomorrow · \(model.tomorrow.description)").font(.caption2)}
        }.foregroundStyle(.white)
    }
    func verseText(_ text:String,size:CGFloat)->some View {
        Text(text).font(.system(size:size)).fixedSize(horizontal:false,vertical:true)
    }
    @ViewBuilder func overflow(text:String,bounds:CGSize)->some View {
        if let pages=WidgetPager.pages(text,width:bounds.width,height:bounds.height-27,fontSize:12),!pages.isEmpty {
            let key="gita.page.\(String(describing:entry.family)).\(model.id).\(model.contentVersion).\(Int(bounds.width))x\(Int(bounds.height))"
            let page=max(0,UserDefaults.standard.integer(forKey:key))%pages.count
            VStack(alignment:.leading,spacing:2) {
                Text(pages[page]).font(.system(size:12)).fixedSize(horizontal:false,vertical:true)
                if pages.count>1 {
                    HStack {
                        Text("\(page+1) of \(pages.count)").font(.caption2)
                        Spacer()
                        Button(intent:NextGitaPage(key:key,count:pages.count)) {Image(systemName:"chevron.right").font(.caption.bold())}
                            .buttonStyle(.plain).accessibilityLabel("Next verse part")
                    }
                }
            }
        } else {Text("Open app for the full verse.").font(.caption)}
    }
}
@main struct GitaWidgetBundle:WidgetBundle {
    var body:some Widget {DailyGitaWidget()}
}
struct DailyGitaWidget:Widget {
    var body:some WidgetConfiguration {
        StaticConfiguration(kind:"GitaDailyDarshan",provider:GitaProvider()) {GitaWidgetView(entry:$0)}
            .configurationDisplayName("Gita Daily Darshan")
            .description("Your daily Bhagavad Gita reference and devotional theme.")
            .supportedFamilies([.systemSmall,.systemMedium,.systemLarge,.accessoryCircular,.accessoryRectangular,.accessoryInline])
    }
}
