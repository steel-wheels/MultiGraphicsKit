/*
 * @file MIMetalAtlasView.swift
 * @description Define MIMetalAtlasView class
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

import  MultiUIKit
import  MultiDataKit
import  MetalKit
#if os(OSX)
import  AppKit
#else   // os(OSX)
import  UIKit
#endif  // os(OSX)

#if os(OSX)

open class MIMetalAtlasView: MIMetalView
{
        typealias FontAtlas = MIAtlasTable.FontAtlas

        private var mPipelineState:     MTLRenderPipelineState?         = nil
        private var mFont               = NSFont.monospacedSystemFont(ofSize: 48.0, weight: .regular)
        private var mFontAtlas          : FontAtlas?    = nil
        private var mConsoleText        = MIConsoleText(width: 1, height: 1, color: MGFontColor.defaultColor)
        private var mAtlasTable         = MIAtlasTable()
        private var mAtlasTexture       : MTLTexture?                   = nil
        private var mAtlasBuffer        : MTLBuffer?                    = nil
        private var mCommandEncoder     : MIAtlasCommandEncoder?        = nil
        private var mCurrentEncoder     : MTLRenderCommandEncoder?      = nil
        private var mPointSizeMargin    : CGSize                        = CGSize(width: 10.0, height: 10.0)
        private var mPixelSizeMargin    : CGSize                        = CGSize(width: 10.0, height: 10.0)

        public var consoleText: MIConsoleText { get { return mConsoleText }}

        public var margin: CGSize {
                get      { return mPointSizeMargin   }
                set(val) { mPointSizeMargin = val    }
        }

        open override func setup(frame frm: CGRect) {
                super.setup(frame: frm)
                do {
                        let atlas     = try mAtlasTable.allocateFontAtlas(font: mFont)
                        mFontAtlas    = atlas
                        mAtlasTexture = try allocateTexture(image: atlas.cgImage, options: nil)
                        let pstate = try MIRenderPipelineState.allocateTextureRenderPipelineState(view: self.metalView, vertexShader: .atlasVertexShader, fragmentShader: .atlasFragmentShader)
                        mPipelineState = pstate
                        mCommandEncoder = MIAtlasCommandEncoder(view: self.metalView, pipelineState: pstate)
                } catch {
                        NSLog("[Error] Failed to allocate mAtlasTexture")
                }
        }

        open override func contentSizeUpdated(pointSize ptsize: CGSize, pixelSize pxsize: CGSize) {
                super.contentSizeUpdated(pointSize: ptsize, pixelSize: pxsize)
                guard let atlas = mFontAtlas else {
                        NSLog("[Error] No font atlas")
                        return
                }

                mPixelSizeMargin = super.convertPointSizeToPixelSize(mPointSizeMargin)

                let cellSize = atlas.cellSize
                let width  = Int((pxsize.width  - mPixelSizeMargin.width  * 2.0) / cellSize.width)
                let height = Int((pxsize.height - mPixelSizeMargin.height * 2.0) / cellSize.height)
                NSLog("metal: width=\(width), height=\(height)")
                mConsoleText.resize(width: width, height: height)

                if let cmdenc = mCommandEncoder {
                        NSLog("resize command encoder")
                        let _ = cmdenc.resize(to: pxsize)
                } else {
                        NSLog("[Error] No command encoder")
                }
        }

        open override func draw(in view: MTKView) {
                guard let atlas = mFontAtlas, let encoder = mCommandEncoder,
                      let atlasTex = mAtlasTexture, let drawable = view.currentDrawable  else {
                        NSLog("[Error] No font atlas")
                        return
                }
                do {
                        let viewpoint = MGViewPoint2D.makeViewPoint2D(viewPortSize: self.drawablePixelSize)
                        let vertices  = allocateVertices(fontAtlas: atlas)
                        let fcolors   = allocateFontColors()
                        if vertices.count > 0 {
                                let uniformBuf = try allocateViewPoint2DBuffer(viewPoints: [viewpoint])
                                let vertexBuf  = try allocateVertexBuffer(vertices: vertices)
                                let colorBuf   = try allocateFontColorBuffer(colors: fcolors)
                                let dev    = super.device
                                let cmdq   = try dev.makingCommandQueue()
                                let cmdbuf = try cmdq.makingCommandBuffer()
                                mCurrentEncoder = try encoder.allocate(commandBuffer: cmdbuf, atrasTexture: atlasTex, uniformBuffer: uniformBuf, vertexNum: vertices.count, vertexBuffer: vertexBuf, fontColorBuffer: colorBuf)
                                cmdbuf.present(drawable)
                                cmdbuf.commit()
                        }
                } catch {
                        NSLog("[Error] Failed to allocate buffers")
                }
        }

        private func allocateAtlasBuffer(device dev: MTLDevice, size: CGSize) throws -> MTLBuffer {
                // Set up a simple MTLBuffer with vertices which include texture coordinates
                let quadVertices = QuadVertices2f.allocateFor2DImage(size: size)
                return try MGVertex2f.makeBuffer(device: dev, vertexes: quadVertices)
        }

        private func allocateViewPoint2DBuffer(viewPoints: Array<MGViewPoint2D>) throws -> MTLBuffer {
                let len = MemoryLayout<MGViewPoint2D>.stride * viewPoints.count
                if let buf = self.device.makeBuffer(bytes: viewPoints, length: len, options: .storageModeShared) {
                        return buf
                } else {
                        throw MIGraphicsError.objectAllocationFailure("MTLBuffer")
                }
        }

        private func allocateVertices(fontAtlas atlas: FontAtlas) -> Array<MGVertex2f> {
                var result: Array<MGVertex2f> = []
                let tablewidth  = mConsoleText.width
                let tableheight = mConsoleText.height
                let cellwidth   = atlas.cellSize.width
                let cellheight  = atlas.cellSize.height

                var ypos: CGFloat = mPixelSizeMargin.height
                for y in 0..<tableheight {
                        var xpos: CGFloat = mPixelSizeMargin.width
                        for x in 0..<tablewidth {
                                /* allocate vertices */
                                let char = mConsoleText.get(row: y, column: x)
                                let tblpos: CGPoint
                                if let glyph = atlas.glyphs[char.character.code] {
                                        tblpos = glyph.drawPoint
                                } else {
                                        NSLog("[Error] No gplyph")
                                        tblpos = CGPoint(x: 0.0, y: 0.0)
                                }
                                let drawpos  = CGPoint(x: xpos, y: ypos)
                                let vertices = QuadVertices2f.allocateForAtlasFont(atlasPosition: tblpos, atlasSize: atlas.tableSize, fontSize: atlas.cellSize, drawPosition: drawpos)
                                result.append(contentsOf: vertices)

                                /* update position */
                                xpos += cellwidth
                        }
                        ypos += cellheight
                }
                return result
        }

        private func allocateVertexBuffer(vertices: Array<MGVertex2f>) throws -> MTLBuffer {
                let len = MemoryLayout<MGVertex2f>.stride * vertices.count
                if let buf = self.device.makeBuffer(bytes: vertices, length: len, options: .storageModeShared) {
                        return buf
                } else {
                        throw MIGraphicsError.objectAllocationFailure("MTLBuffer")
                }
        }

        private func allocateFontColors() -> Array<MGFontColor> {
                var result: Array<MGFontColor> = []
                let tablewidth  = mConsoleText.width
                let tableheight = mConsoleText.height
                for y in 0..<tableheight {
                        for x in 0..<tablewidth {
                                let char = mConsoleText.get(row: y, column: x)
                                result.append(char.color)
                        }
                }
                return result
        }

        private func allocateFontColorBuffer(colors: Array<MGFontColor>) throws -> MTLBuffer {
                let len = MemoryLayout<MGFontColor>.stride * colors.count
                if let buf = self.device.makeBuffer(bytes: colors, length: len, options: .storageModeShared) {
                        return buf
                } else {
                        throw MIGraphicsError.objectAllocationFailure("MTLBuffer")
                }
        }
}

#endif // os(OSX)

