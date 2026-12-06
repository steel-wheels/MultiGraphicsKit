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

        static func makeUniforms(x: Float, y: Float, width: Float, height: Float, rotation: Float) -> Uniforms {
                let c = cos(rotation)
                let s = sin(rotation)

                let scale = simd_float4x4(
                    SIMD4<Float>(width, 0, 0, 0),
                    SIMD4<Float>(0, height, 0, 0),
                    SIMD4<Float>(0, 0, 1, 0),
                    SIMD4<Float>(0, 0, 0, 1)
                )

                let rotate = simd_float4x4(
                    SIMD4<Float>( c, s, 0, 0),
                    SIMD4<Float>(-s, c, 0, 0),
                    SIMD4<Float>( 0, 0, 1, 0),
                    SIMD4<Float>( 0, 0, 0, 1)
                )

                let translate = simd_float4x4(
                    SIMD4<Float>(1, 0, 0, 0),
                    SIMD4<Float>(0, 1, 0, 0),
                    SIMD4<Float>(0, 0, 1, 0),
                    SIMD4<Float>(x, y, 0, 1)
                )

                let modelMatrix =
                    translate * rotate * scale

                return Uniforms(
                    mvpMatrix: modelMatrix
                )
        }

        static func allocateUniforms(asciiText atext: MIAsciiText, fontAtlas atlas: FontAtlas) -> (Array<Uniforms>, Array<Vertex2f>) {
                var result0: Array<Uniforms> = []
                var result1: Array<Vertex2f> = []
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
                                let vertices = QuadVertices2f.allocateForAtlasFont(atlasPosition: glyph.positionInTable, atlasSize: atlas.nsImage.size,fontSize: atlas.cellSize)
                                result1.append(contentsOf: vertices)

                                /* Uniforms */
                                let uniform = MIAsciiText.makeUniforms(x:      Float(xpos),
                                                                       y:      Float(ypos),
                                                                       width:  Float(cellwidth),
                                                                       height: Float(cellheight),
                                                                       rotation: 0.0)
                                /* append 6 times */
                                for _ in 0..<vertices.count {
                                        result0.append(uniform)
                                }

                                /* update position */
                                xpos += cellwidth
                        }
                        ypos += cellheight
                }
                return (result0, result1)
        }
}
#endif // os(OSX)

