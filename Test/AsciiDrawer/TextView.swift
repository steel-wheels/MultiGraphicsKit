//
//  TextView.swift
//  AsciiDrawer
//
//  Created by Tomoo Hamada on 2026/11/22.
//

import MultiGraphicsKit
import MultiDataKit
import MultiUIKit
import AppKit
import Foundation

public class TextView: MIMetalAtlasView
{
        open override func setup(frame frm: CGRect) {
                super.setup(frame: frm)
        }

        open override func contentSizeUpdated(pointSize ptsize: CGSize, pixelSize pxsize: CGSize) {
                super.contentSizeUpdated(pointSize: ptsize, pixelSize: pxsize)

                super.backgroundColor = MIColor.blue

                let console = self.consoleText
                console.set(backgroundColor: MGColor.black)

                let fontcolor = MGFontColor.from(foregroundColor: MIColor.green,
                                                 backgroundColor: MIColor.black)

                for x in 0..<console.width {
                        for y in 0..<console.height {
                                console.put(x: x, y: y, character: "-", color: fontcolor)
                        }
                }

                console.put(x: 0, y: 0, character: "H", color: fontcolor)
                console.put(x: 1, y: 1, character: "e", color: fontcolor)
                console.put(x: 2, y: 2, character: "l", color: fontcolor)
                console.put(x: 3, y: 3, character: "l", color: fontcolor)
                console.put(x: 4, y: 4, character: "o", color: fontcolor)
        }
}

