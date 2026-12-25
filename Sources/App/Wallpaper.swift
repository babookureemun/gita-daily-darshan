import UIKit
import AppIntents
import UniformTypeIdentifiers

enum WallpaperFailure: LocalizedError {
    case missingVerse, doesNotFit, encoding
    var errorDescription:String? {
        switch self {
        case .missingVerse:return "The text for today's verse is not bundled. Existing wallpaper was not changed."
        case .doesNotFit:return "The complete verse does not fit the safe text area at a readable size."
        case .encoding:return "The wallpaper image could not be encoded."
        }
    }
}

enum WallpaperRenderer {
    // iPhone 14 native pixels. Deliberately conservative text zone below clock.
    static func render(model:DailyDarshan) throws -> (image:UIImage,data:Data) {
        guard let verse=model.verse else {throw WallpaperFailure.missingVerse}
        let size=CGSize(width:1170,height:2532)
        let safe=CGRect(x:96,y:850,width:978,height:1180)
        let paragraph=NSMutableParagraphStyle();paragraph.alignment = .center;paragraph.lineSpacing=15;paragraph.lineBreakMode = .byWordWrapping
        func attributes(_ font: UIFont, _ color: UIColor) -> [NSAttributedString.Key:Any] {
            [.font:font,.foregroundColor:color,.paragraphStyle:paragraph]
        }
        func height(_ text:String,_ attrs:[NSAttributedString.Key:Any]) -> CGFloat {
            ceil((text as NSString).boundingRect(with:CGSize(width:safe.width,height:10000),options:[.usesLineFragmentOrigin,.usesFontLeading],attributes:attrs,context:nil).height)
        }
        let white=UIColor(white:0.98,alpha:1),gold=UIColor(red:0.96,green:0.77,blue:0.43,alpha:1)
        let heading=model.preview ? "PREVIEW • "+model.headline : model.headline
        let headingAttrs=attributes(.systemFont(ofSize:38,weight:.semibold),gold)
        let refAttrs=attributes(.systemFont(ofSize:83,weight:.light),white)
        let footAttrs=attributes(.systemFont(ofSize:33),white)
        let footer=(verse.kind=="meaning" ? "English meaning · Prototype" : verse.attribution)+"\n"+model.civilDate
        let badge=model.kartik && model.featured != nil ? "Kartik Maas · Shri Damodar" : ""
        let badgeHeight=badge.isEmpty ? 0 : height(badge,headingAttrs)+18
        let headerHeight=height(heading,headingAttrs)+height("Gita "+model.id.description,refAttrs)+badgeHeight+52
        let footerHeight=height(footer,footAttrs)+24
        let available=safe.height-headerHeight-footerHeight
        var chosen:[NSAttributedString.Key:Any]?
        for n in stride(from:64,through:38,by:-2) {
            let font=UIFont(name:"Georgia",size:CGFloat(n)) ?? .systemFont(ofSize:CGFloat(n))
            let a=attributes(font,white)
            if height(verse.text,a)<=available {chosen=a;break}
        }
        guard let bodyAttrs=chosen else {throw WallpaperFailure.doesNotFit}
        let format=UIGraphicsImageRendererFormat();format.scale=1;format.opaque=true
        let renderer=UIGraphicsImageRenderer(size:size,format:format)
        let image=renderer.image { ctx in
            let colors:[CGColor]=model.kartik ? [UIColor(red:0.38,green:0.13,blue:0.07,alpha:1).cgColor,UIColor(red:0.08,green:0.11,blue:0.16,alpha:1).cgColor] : [UIColor(red:0.07,green:0.19,blue:0.23,alpha:1).cgColor,UIColor(red:0.08,green:0.11,blue:0.18,alpha:1).cgColor]
            if let gradient=CGGradient(colorsSpace:CGColorSpaceCreateDeviceRGB(),colors:colors as CFArray,locations:[0,1]) {
                ctx.cgContext.drawLinearGradient(gradient,start:.zero,end:CGPoint(x:size.width,y:size.height),options:[])
            } else {UIColor.black.setFill();ctx.fill(CGRect(origin:.zero,size:size))}
            // Decorative golden line; no unsafe or unlicensed imagery.
            gold.setStroke()
            let path=UIBezierPath();path.move(to:CGPoint(x:470,y:810));path.addLine(to:CGPoint(x:700,y:810));path.lineWidth=3;path.stroke()
            var y=safe.minY
            func draw(_ text:String,_ attrs:[NSAttributedString.Key:Any],gap:CGFloat) {
                let h=height(text,attrs)
                (text as NSString).draw(with:CGRect(x:safe.minX,y:y,width:safe.width,height:h+2),options:[.usesLineFragmentOrigin,.usesFontLeading],attributes:attrs,context:nil)
                y += h+gap
            }
            draw(heading,headingAttrs,gap:18)
            if !badge.isEmpty {draw(badge,headingAttrs,gap:18)}
            draw("Gita "+model.id.description,refAttrs,gap:34)
            draw(verse.text,bodyAttrs,gap:24)
            draw(footer,footAttrs,gap:0)
        }
        guard let bytes=image.pngData() else {throw WallpaperFailure.encoding}
        return (image,bytes)
    }
}

struct GenerateGitaWallpaper: AppIntent {
    static var title:LocalizedStringResource = "Generate Gita Wallpaper"
    static var description=IntentDescription("Create today's Gita wallpaper as a PNG. Does not change the wallpaper itself.")
    static var openAppWhenRun:Bool=false
    @MainActor func perform() async throws -> some IntentResult & ReturnsValue<IntentFile> {
        let (catalog,calendar)=BundledData.load()
        let model=DailyDarshan.resolve(date:Date(),catalog:catalog,calendar:calendar)
        let result=try WallpaperRenderer.render(model:model)
        return .result(value:IntentFile(data:result.data,filename:"Gita-\(model.civilDate).png",type:.png))
    }
}
struct GitaShortcuts: AppShortcutsProvider {
    static var appShortcuts:[AppShortcut] {
        AppShortcut(intent:GenerateGitaWallpaper(),phrases:["Generate Gita wallpaper with \(.applicationName)"],shortTitle:"Gita Wallpaper",systemImageName:"photo")
    }
}
