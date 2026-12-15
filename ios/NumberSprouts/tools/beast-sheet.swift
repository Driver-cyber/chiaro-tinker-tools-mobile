//  beast-sheet.swift — draws every beast on one PNG, to check the art on the Mac.
//
//    swiftc -parse-as-library NumberSprouts/BeastArt.swift NumberSprouts/Beasts.swift \
//      tools/beast-sheet.swift -o /tmp/beast-sheet && /tmp/beast-sheet out.png

import SwiftUI
import AppKit

struct Sheet: View {
    var body: some View {
        let cols = Array(repeating: GridItem(.fixed(150), spacing: 8), count: 7)
        LazyVGrid(columns: cols, spacing: 8) {
            ForEach(Beasts.all) { s in
                VStack(spacing: 2) {
                    BeastArt(look: s.look).frame(width: 140, height: 140)
                    Text(s.name).font(.system(size: 15, weight: .heavy, design: .rounded)).foregroundStyle(Color(rgb: 0x1F2333))
                    Text(s.element.name).font(.system(size: 12, weight: .bold, design: .rounded)).foregroundStyle(s.element.color)
                }
                .padding(6)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
            }
            VStack { BeastArt(look: Beasts.all[0].look, silhouette: true).frame(width: 140, height: 140); Text("silhouette") }
                .padding(6).background(Color.white, in: RoundedRectangle(cornerRadius: 16))
        }
        .padding(16)
        .background(Color(rgb: 0xFFF7E8))
    }
}

@main
struct Main {
    @MainActor static func main() {
        let r = ImageRenderer(content: Sheet())
        r.scale = 1.5
        guard let img = r.nsImage, let tiff = img.tiffRepresentation,
              let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]) else { print("render failed"); return }
        try! png.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
    }
}
