/*
 * @file MIAsciiText.swift
 * @description Extend MIAsciiText class
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

#if os(OSX)

import MultiDataKit
import Metal
import AppKit
import Foundation
import simd

public extension MIAsciiText
{
        typealias FontAtlas = MIAtlasTable.FontAtlas

        static func allocateUniform(pixelSize pxsize: CGSize) -> Uniforms {
                return Uniforms(viewportSize: SIMD2<UInt32>(UInt32(pxsize.width), UInt32(pxsize.height)))
        }

        static func allocateVertices(asciiText atext: MIAsciiText, fontAtlas atlas: FontAtlas) -> Array<Vertex2f> {
                var result: Array<Vertex2f> = []
                let tablewidth  = atext.width
                let tableheight = atext.height
                let cellwidth   = atlas.cellSize.width
                let cellheight  = atlas.cellSize.height

                var ypos: CGFloat = cellheight
                for y in 0..<tableheight {
                        var xpos: CGFloat = 0.0
                        for x in 0..<tablewidth {
                                /* allocate vertices */
                                let code     = atext.get(row: y, column: x)
                                let glyph    = atlas.glyph(for: code.asciiCode)
                                let drawpos  = CGPoint(x: xpos, y: ypos)
                                let vertices = QuadVertices2f.allocateForAtlasFont(atlasPosition: glyph.positionInTable, atlasSize: atlas.nsImage.size, fontSize: atlas.cellSize, drawPosition: drawpos)
                                result.append(contentsOf: vertices)

                                /* update position */
                                xpos += cellwidth
                        }
                        ypos += cellheight
                }
                return result
        }

}

#endif // os(OSX)

