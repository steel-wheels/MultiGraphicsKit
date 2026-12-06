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

                let table = super.asciiText
                if table.height > 0 && table.width > 0 {
                        let width  = table.width
                        let height = table.height
                        NSLog("update ascii table: w=\(width) h=\(height)")
                        for h in 0..<width {
                                for v in 0..<height {
                                        table.put(row: v, column: h, character: MIAsciiCharacter(character: "*"))
                                }
                        }
                }
        }
}

