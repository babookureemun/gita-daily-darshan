import SwiftUI
import UIKit

@main struct GitaDailyDarshanApp: App {
    var body: some Scene { WindowGroup { RootView() } }
}

private let ink = Color(red:0.13,green:0.20,blue:0.29)
private let gold = Color(red:0.83,green:0.57,blue:0.25)

struct RootView: View {
    private let data = BundledData.load()
    // Test hook: launching with `-startTab N` opens tab N (0 Today ... 3 Settings). Used by CI screenshots.
    @State private var tab = min(max(UserDefaults.standard.integer(forKey:"startTab"),0),3)
    var body: some View {
        TabView(selection:$tab) {
            TodayView(catalog:data.0,calendar:data.1).tabItem { Label("Today",systemImage:"sun.max") }.tag(0)
            LibraryView(catalog:data.0).tabItem { Label("Chapters",systemImage:"book.closed") }.tag(1)
            WallpaperView(catalog:data.0,calendar:data.1).tabItem { Label("Wallpaper",systemImage:"photo") }.tag(2)
            AboutView(catalog:data.0,calendar:data.1).tabItem { Label("Settings",systemImage:"gearshape") }.tag(3)
        }.tint(Color(red:0.60,green:0.29,blue:0.12))
    }
}

struct VerseCard: View {
    let model: DailyDarshan
    var body: some View {
        VStack(alignment:.leading,spacing:18) {
            HStack {
                Image(systemName:model.kartik ? "flame.fill" : "sun.max")
                    .font(.title2).foregroundStyle(gold)
                Text(model.headline.uppercased()).font(.caption.weight(.semibold)).tracking(1)
                Spacer()
            }
            if model.kartik && model.featured != nil {
                Text("Kartik Maas • Shri Damodar").font(.caption.weight(.medium)).foregroundStyle(gold)
            }
            Text(model.id.description).font(.system(size:66,weight:.light,design:.serif))
                .accessibilityLabel("Chapter \(model.id.chapter), verse \(model.id.verse)")
            Text(GitaCycle.chapterName(model.id)).font(.subheadline).foregroundStyle(.white.opacity(0.78))
            Rectangle().fill(gold.opacity(0.75)).frame(width:46,height:2)
            if let verse=model.verse {
                Text(verse.text).font(.system(.title3,design:.serif)).lineSpacing(5)
                Text(verse.kind == "meaning" ? "English meaning • Prototype" : verse.attribution)
                    .font(.caption).foregroundStyle(.white.opacity(0.75))
            } else {
                Text("Text not yet bundled for this verse.").font(.title3)
                Text("The reference is correct; the full approved edition is still being prepared.").font(.caption).foregroundStyle(.white.opacity(0.8))
            }
            HStack {
                ProgressView(value:Double(model.id.verse),total:Double(GitaCycle.counts[model.id.chapter-1])).tint(gold)
                Text("\(model.id.verse) / \(GitaCycle.counts[model.id.chapter-1])").font(.caption.monospacedDigit())
            }
        }
        .foregroundStyle(.white)
        .padding(25)
        .frame(maxWidth:.infinity,alignment:.leading)
        .background {
            RoundedRectangle(cornerRadius:26).fill(LinearGradient(colors:model.kartik ? [Color(red:0.43,green:0.14,blue:0.08),ink] : [ink,Color(red:0.12,green:0.32,blue:0.34)],startPoint:.topLeading,endPoint:.bottomTrailing))
        }
    }
}

struct TodayView: View {
    let catalog: VerseCatalog
    let calendar: DevotionalCalendar
    @State private var preview: PreviewTheme? = nil
    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from:.now,by:60)) { context in
                let model=DailyDarshan.resolve(date:context.date,catalog:catalog,calendar:calendar,preview:preview)
                ScrollView {
                    VStack(alignment:.leading,spacing:20) {
                        Text(model.civilDate + "  •  Oakville / Toronto")
                            .font(.subheadline).foregroundStyle(.secondary)
                        if model.preview {
                            Label("Design preview — not today's observance",systemImage:"eye").font(.caption.weight(.semibold)).foregroundStyle(.orange)
                        }
                        VerseCard(model:model)
                        if let featured=model.featured,let ref=featured.feature {
                            VStack(alignment:.leading,spacing:8) {
                                Text("Festival reflection").font(.caption.weight(.bold)).foregroundStyle(.secondary)
                                Text("\(featured.title) · \(ref.description)").font(.headline)
                                Text(model.special?.text ?? "This special verse is not yet bundled.")
                            }.padding(18).frame(maxWidth:.infinity,alignment:.leading).background(.thinMaterial,in:RoundedRectangle(cornerRadius:18))
                        }
                        HStack {
                            Label("Tomorrow",systemImage:"calendar").foregroundStyle(.secondary)
                            Spacer();Text("Gita \(model.tomorrow.description)").fontWeight(.semibold)
                        }.padding(.vertical,5)
                        if !model.calendarCovered && !model.preview {
                            Label("Festival dates awaiting local calendar verification",systemImage:"calendar.badge.exclamationmark").font(.caption).foregroundStyle(.secondary)
                        }
                        Picker("Preview theme",selection:$preview) {
                            Text("Live").tag(nil as PreviewTheme?)
                            ForEach(PreviewTheme.allCases) { theme in Text(theme.rawValue).tag(Optional(theme)) }
                        }.pickerStyle(.menu)
                        Text("Preview themes do not change the daily verse or actual wallpaper automation.").font(.caption).foregroundStyle(.secondary)
                    }.padding()
                }
            }.navigationTitle("Daily Darshan")
        }
    }
}
struct LibraryView: View {
    let catalog: VerseCatalog
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("\(catalog.records.count) of \(GitaCycle.total) verse texts bundled").font(.subheadline).foregroundStyle(.secondary)
                }
                ForEach(1...18,id:\.self) { c in
                    NavigationLink {
                        List(1...GitaCycle.counts[c-1],id:\.self) { v in
                            let id=VerseID(chapter:c,verse:v)
                            NavigationLink {
                                ScrollView {
                                    VStack(alignment:.leading,spacing:20) {
                                        Text(id.description).font(.system(size:60,weight:.light,design:.serif))
                                        Text(GitaCycle.chapterName(id)).foregroundStyle(.secondary)
                                        if let record=catalog.record(id) {
                                            Text(record.text).font(.system(.title3,design:.serif))
                                            Text(record.attribution).font(.caption).foregroundStyle(.secondary)
                                        } else { Text("Text is not yet bundled for this verse.") }
                                    }.frame(maxWidth:.infinity,alignment:.leading).padding()
                                }.navigationTitle("Verse \(id.description)")
                            } label: {
                                HStack { Text("Verse \(v)");Spacer(); if catalog.record(id)==nil { Text("Pending").font(.caption).foregroundStyle(.secondary) } }
                            }
                        }.navigationTitle("Chapter \(c)")
                    } label: {
                        VStack(alignment:.leading,spacing:5) {
                            Text("\(c). \(GitaCycle.names[c-1])").font(.headline)
                            Text("\(GitaCycle.counts[c-1]) verses").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }.navigationTitle("Bhagavad Gita")
        }
    }
}
struct WallpaperView: View {
    let catalog:VerseCatalog
    let calendar:DevotionalCalendar
    @State private var imageURL:URL?
    @State private var image:UIImage?
    @State private var error:String?
    @State private var preview:PreviewTheme?=nil
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment:.leading,spacing:18) {
                    Text("Your daily verse, on your actual iPhone wallpaper.").font(.title2.bold())
                    Picker("Preview appearance",selection:$preview) {
                        Text("Live").tag(nil as PreviewTheme?)
                        ForEach(PreviewTheme.allCases) { t in Text(t.rawValue).tag(Optional(t)) }
                    }.pickerStyle(.menu)
                    if let image {
                        Image(uiImage:image).resizable().scaledToFit().frame(maxHeight:460).frame(maxWidth:.infinity).clipShape(RoundedRectangle(cornerRadius:24))
                    }
                    Button("Generate wallpaper preview") {
                        do {
                            let model=DailyDarshan.resolve(date:Date(),catalog:catalog,calendar:calendar,preview:preview)
                            let result=try WallpaperRenderer.render(model:model)
                            image=result.image
                            // Preview themes are never exported as current-day wallpaper.
                            imageURL=nil
                            if !model.preview {
                                let upload=FileManager.default.temporaryDirectory.appendingPathComponent("Gita-\(model.civilDate).png")
                                try result.data.write(to:upload,options:.atomic);imageURL=upload
                            }
                            error=nil
                        } catch { image=nil;imageURL=nil;self.error=error.localizedDescription }
                    }.buttonStyle(.borderedProminent)
                    .onChange(of:preview) { _,_ in image=nil;imageURL=nil;error=nil }
                    if let error { Text(error).font(.callout).foregroundStyle(.red) }
                    if let imageURL { ShareLink(item:imageURL) { Label("Share or save PNG",systemImage:"square.and.arrow.up") } }
                    Divider()
                    Text("Daily automation").font(.headline)
                    Text("In Shortcuts, create a shortcut with Generate Gita Wallpaper, then Set Wallpaper Photo. Choose your screen and test it manually. Add a Time of Day automation at 12:05 a.m. and enable Run Immediately if available. Device testing is still required.")
                    Text("No wallpaper is set directly by this app. If today's text is unavailable, the action fails without replacing the existing screen.").font(.caption).foregroundStyle(.secondary)
                }.padding()
            }.navigationTitle("Wallpaper")
        }
    }
}
struct AboutView: View {
    let catalog:VerseCatalog;let calendar:DevotionalCalendar
    var body: some View {
        NavigationStack {
            List {
                Section("Daily reading") {
                    LabeledContent("Cycle",value:"701 days")
                    LabeledContent("Time zone",value:"America/Toronto")
                    LabeledContent("Chapter 13",value:"35 verses")
                }
                Section("Offline content") {
                    LabeledContent("Texts",value:"\(catalog.records.count) / 701")
                    LabeledContent("Edition",value:catalog.status == "approved" ? "Annie Besant, 1922" : "Prototype meanings")
                    LabeledContent("Calendar",value:calendar.approved ? "Approved" : "Pending review")
                    Text(catalog.status == "approved" ? "English translation by Annie Besant, 4th edition (Madras, 1922). Public domain; text from Wikisource." : "The preview uses original explanatory meanings; a rights-cleared complete edition is required before release.")
                }
                Section("Privacy") {
                    Text("No account, tracking, location permission, network calls or paid API keys. Data is bundled on device.")
                }
            }.navigationTitle("Settings")
        }
    }
}
