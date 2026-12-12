/*
 * @file MIAsciiTextUtil.swift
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

        static func makeUniforms(viewPortSize size: CGSize) -> Uniforms {
                let viewportSize: vector_uint2 = vector_uint2(UInt32(size.width), UInt32(size.height))
                return Uniforms(viewportSize: viewportSize)
        }

        func allocateUniforms(viewPortSize vsize: CGSize) -> Uniforms {
                return MIAsciiText.makeUniforms(viewPortSize: vsize)
        }

        func allocateVertices(fontAtlas atlas: FontAtlas) -> Array<Vertex2f> {
                var result: Array<Vertex2f> = []
                let tablewidth  = self.width
                let tableheight = self.height
                let cellwidth   = atlas.cellSize.width
                let cellheight  = atlas.cellSize.height

                var ypos: CGFloat = 0.0
                for y in 0..<tableheight {
                        var xpos: CGFloat = 0.0
                        for x in 0..<tablewidth {
                                /* allocate vertices */
                                let code     = self.get(row: y, column: x)
                                let tblpos: CGPoint
                                if let glyph = atlas.glyphs[code.asciiCode] {
                                        tblpos = glyph.frame.origin
                                } else {
                                        NSLog("[Error] No gplyph")
                                        tblpos = CGPoint(x: 0.0, y: 0.0)
                                }
                                let drawpos  = CGPoint(x: xpos, y: ypos)
                                let vertices = QuadVertices2f.allocateForAtlasFont(atlasPosition: tblpos, atlasSize: atlas.nsImage.size, fontSize: atlas.cellSize, drawPosition: drawpos)
                                result.append(contentsOf: vertices)

                                /* update position */
                                xpos += cellwidth
                        }
                        ypos += cellheight
                }
                return result
        }
}

#endif

