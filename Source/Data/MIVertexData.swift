/*
 * @file MIVertexData.swift
 * @description Define data types for vertex
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

import MultiDataKit
import Metal
import Foundation

public extension MGVertex2f
{
        static func make(position pos: CGPoint, coodinate cood: CGPoint) -> MGVertex2f {
                let vpos:  vector_float2 = SIMD2(Float(pos.x ), Float(pos.y ))
                let vcood: vector_float2 = SIMD2(Float(cood.x), Float(cood.y))
                return MGVertex2f(position: vpos, textureCoordinate: vcood)
        }

        static func size() -> Int {
                return MemoryLayout<MGVertex2f>.size
        }

        static func stride() -> Int {
                return MemoryLayout<MGVertex2f>.stride
        }

        static func makeBuffer(device dev: MTLDevice, vertexes vecs: Array<MGVertex2f>) throws -> MTLBuffer {
            let len = MGVertex2f.stride() * vecs.count
            if let buf = dev.makeBuffer(bytes: vecs, length: len, options: .storageModeShared) {
                    return buf
            } else {
                    throw MIGraphicsError.objectAllocationFailure("MTLBuffer")
            }
        }
}

public class QuadVertices2f
{
        public static func allocateFor2DImage(size: CGSize) -> Array<MGVertex2f> {
                let hwidth   = Float(size.width  / 2.0)
                let hheight  = Float(size.height / 2.0)
                let quadVertices: Array<MGVertex2f> = [
                        // Pixel positions, Texture coordinates
                        MGVertex2f(position: SIMD2(+hwidth, -hheight), textureCoordinate: SIMD2(1.0, 1.0)),
                        MGVertex2f(position: SIMD2(-hwidth, -hheight), textureCoordinate: SIMD2(0.0, 1.0)),
                        MGVertex2f(position: SIMD2(-hwidth, +hheight), textureCoordinate: SIMD2(0.0, 0.0)),
                        MGVertex2f(position: SIMD2(+hwidth, -hheight), textureCoordinate: SIMD2(1.0, 1.0)),
                        MGVertex2f(position: SIMD2(-hwidth, +hheight), textureCoordinate: SIMD2(0.0, 0.0)),
                        MGVertex2f(position: SIMD2(+hwidth, +hheight), textureCoordinate: SIMD2(1.0, 0.0)),
                ]
                return quadVertices
        }

        public static var vertexCount: Int = 6

        public static func allocateForAtlasFont(atlasPosition atlaspos: CGPoint, atlasSize atlassize: CGSize, fontSize fntsize: CGSize, drawPosition drawpos: CGPoint) -> Array<MGVertex2f> {
                let x0 = Float(drawpos.x)
                let y0 = Float(drawpos.y)
                let x1 = Float(drawpos.x + fntsize.width)
                let y1 = Float(drawpos.y + fntsize.height)

                let u0 = Float((atlaspos.x                 ) / atlassize.width    )
                let u1 = Float((atlaspos.x + fntsize.width ) / atlassize.width    )
                let v0 = Float((atlaspos.y                 ) / atlassize.height   )
                let v1 = Float((atlaspos.y + fntsize.height) / atlassize.height   )

                let quadVertices: Array<MGVertex2f> = [
                    MGVertex2f(position: SIMD2<Float>(x1, y1), textureCoordinate: SIMD2<Float>(u1, v1)),
                    MGVertex2f(position: SIMD2<Float>(x0, y1), textureCoordinate: SIMD2<Float>(u0, v1)),
                    MGVertex2f(position: SIMD2<Float>(x0, y0), textureCoordinate: SIMD2<Float>(u0, v0)),
                    MGVertex2f(position: SIMD2<Float>(x1, y1), textureCoordinate: SIMD2<Float>(u1, v1)),
                    MGVertex2f(position: SIMD2<Float>(x0, y0), textureCoordinate: SIMD2<Float>(u0, v0)),
                    MGVertex2f(position: SIMD2<Float>(x1, y0), textureCoordinate: SIMD2<Float>(u1, v0))
                ]

                return quadVertices
        }
}

