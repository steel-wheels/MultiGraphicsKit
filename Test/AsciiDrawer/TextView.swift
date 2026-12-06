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
                table.put(row: 0, column: 0, character: MIAsciiCharacter(character: "H"))
                table.put(row: 0, column: 1, character: MIAsciiCharacter(character: "e"))
                table.put(row: 1, column: 0, character: MIAsciiCharacter(character: "l"))
                table.put(row: 1, column: 1, character: MIAsciiCharacter(character: "l"))
        }
}

