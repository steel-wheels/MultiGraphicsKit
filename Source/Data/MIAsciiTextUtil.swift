/*
 * @file MIAsciiTextUtil.swift
 * @description Extend MIAsciiText class
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

#if os(OSX)

import MultiDataKit
import Metal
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
                let width  = Float(atlas.cellSize.width)
                let height = Float(atlas.cellSize.height)
                var ypos: Float = 0.0
                for _ in 0..<self.width {
                        var xpos: Float = 0.0
                        for _ in 0..<self.height {
                                let vertices = QuadVertices2f.allocateFor2DImage(size: atlas.cellSize)
                                result.append(contentsOf: vertices)
                                xpos += width
                        }
                        ypos += height
                }
                return result
        }
}

#endif

