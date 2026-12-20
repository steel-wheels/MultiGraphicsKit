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
                console.foregroundColor = .green
                console.backgroundColor = .black

                for x in 0..<console.width {
                        for y in 0..<console.height {
                                console.put(row: y, column: x, character: "-")
                        }
                }

                console.put(row: 0, column: 0, character: "H")
                console.put(row: 0, column: 1, character: "e")
                console.put(row: 0, column: 2, character: "l")
                console.put(row: 0, column: 3, character: "l")
                console.put(row: 0, column: 4, character: "o")
        }
}

