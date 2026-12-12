//
//  TextView.swift
//  AsciiDrawer
//
//  Created by Tomoo Hamada on 2026/11/22.
//

import MultiGraphicsKit
import MultiDataKit
import Foundation

public class TextView: MIMetalAtlasView
{
        open override func setup(frame frm: CGRect) {
                super.setup(frame: frm)
        }

        open override func contentSizeUpdated(pointSize ptsize: CGSize, pixelSize pxsize: CGSize) {
                super.contentSizeUpdated(pointSize: ptsize, pixelSize: pxsize)

                for x in 0..<asciiText.width {
                        for y in 0..<asciiText.height {
                                let c = MIAsciiCharacter(character: "!")
                                super.asciiText.put(row: y, column: x, character: c)
                        }
                }
        }
}

