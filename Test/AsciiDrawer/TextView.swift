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
                super.backgroundColor = MIColor.black
        }

        open override func contentSizeUpdated(pointSize ptsize: CGSize, pixelSize pxsize: CGSize) {
                super.contentSizeUpdated(pointSize: ptsize, pixelSize: pxsize)

                for x in 0..<asciiText.width {
                        for y in 0..<asciiText.height {
                                super.asciiText.put(row: y, column: x, character: "-")
                        }
                }
                super.asciiText.put(row: 0, column: 0, character: "H")
                super.asciiText.put(row: 0, column: 1, character: "e")
                super.asciiText.put(row: 0, column: 2, character: "l")
                super.asciiText.put(row: 0, column: 3, character: "l")
                super.asciiText.put(row: 0, column: 4, character: "o")
        }
}

