/*
 * @file MICommandEncoder.swift
 * @description Define
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

import MultiDataKit
import Metal
import MetalKit
import Foundation

open class MIRenderCommandEncoder
{
        private var mView:              MTKView
        private var mPipelineState:     MTLRenderPipelineState
        private var mCurrentSize:       CGSize
        private var mViewport:          MTLViewport

        public init(view: MTKView, pipelineState pstate: MTLRenderPipelineState){
                mView           = view
                mPipelineState  = pstate
                mCurrentSize    = CGSize.zero
                mViewport       = MTLViewport(originX: 0.0, originY: 0.0, width: 1.0, height: 1.0, znear: -1.0, zfar: 1.0)
        }

        public var targetView:    MTKView                { get { return mView            }}
        public var pipelineState: MTLRenderPipelineState { get { return mPipelineState   }}
        public var currentSize:   CGSize                 { get { return mCurrentSize     }}
        public var viewport:      MTLViewport            { get { return mViewport        }}

        public var viewportSize: SIMD2<UInt32> { get {
                return SIMD2(UInt32(currentSize.width), UInt32(currentSize.height))
        }}

        open func resize(to newsize: CGSize) -> Bool {
                let result: Bool = mCurrentSize == newsize
                mCurrentSize = newsize
                mViewport = MTLViewport(originX: 0.0, originY: 0.0,
                            width:  CGFloat(currentSize.width),
                            height: CGFloat(currentSize.height),
                            znear: -1.0, zfar: 1.0)
                return result
        }
}

public class MIImageCommandEncoder: MIRenderCommandEncoder
{
        public enum AAPLVertexInputIndex: Int {
                case AAPLVertexInputIndexVertices     = 0
                case AAPLVertexInputIndexViewportSize = 1
        }

        public enum MGTextureIndex: Int {
                case MGTextureIndexBaseColor = 0
        }

        public override init(view: MTKView, pipelineState pstate: MTLRenderPipelineState){
                super.init(view: view, pipelineState: pstate)
        }

        public override func resize(to newsize: CGSize) -> Bool {
                return super.resize(to: newsize)
        }

        public func allocate(commandBuffer cmdbuf: MTLCommandBuffer, imageBuffer imgbuf: MIImageBuffer, texture tex: MTLTexture) throws -> MTLRenderCommandEncoder {
                let view = super.targetView
                guard let desc = view.currentRenderPassDescriptor, let dev = view.device else {
                        throw MIGraphicsError.nullObject
                }
                let renderEncoder = try cmdbuf.makingRenderCommandEncoder(descriptor: desc)
                renderEncoder.label = "image render encoder"

                // Set the region of the drawable to draw into.
                renderEncoder.setViewport(super.viewport)
                renderEncoder.setRenderPipelineState(pipelineState)
                renderEncoder.setVertexBuffer(try imgbuf.buffer(), offset: 0,
                                              index: AAPLVertexInputIndex.AAPLVertexInputIndexVertices.rawValue)

                let sizebuf = try Vector2u32.makeBuffer(device: dev, vectors: [ super.viewportSize ])
                renderEncoder.setVertexBuffer(sizebuf, offset: 0, index: AAPLVertexInputIndex.AAPLVertexInputIndexViewportSize.rawValue)

                // Set the texture object.  The MGTextureIndexBaseColor enum value corresponds
                ///  to the 'colorMap' argument in the 'samplingShader' function because its
                //   texture attribute qualifier also uses MGTextureIndexBaseColor for its index.
                renderEncoder.setFragmentTexture(tex, index: MGTextureIndex.MGTextureIndexBaseColor.rawValue)

                // Draw the triangles.
                renderEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: imgbuf.vertexCount)

                // end of encoding
                renderEncoder.endEncoding()

                return renderEncoder
        }
}

public class MIAtlasCommandEncoder: MIRenderCommandEncoder
{
        public override init(view: MTKView, pipelineState pstate: MTLRenderPipelineState){
                super.init(view: view, pipelineState: pstate)
        }

        public override func resize(to newsize: CGSize) -> Bool {
                return super.resize(to: newsize)
        }

        private let VertexBufferIndex           = 0
        private let UniformBufferIndex          = 1
        private let FontColorBufferIndex        = 2

        public func allocate(commandBuffer cmdbuf: MTLCommandBuffer, atrasTexture atlasTex: MTLTexture, uniformBuffer uniformBuf: MTLBuffer, vertexNum: Int, vertexBuffer vertexBuf: MTLBuffer, fontColorBuffer fcolorBuf: MTLBuffer) throws -> MTLRenderCommandEncoder {
                let view = super.targetView
                guard let desc = view.currentRenderPassDescriptor else {
                        throw MIGraphicsError.nullObject
                }
                let renderEncoder = try cmdbuf.makingRenderCommandEncoder(descriptor: desc)
                renderEncoder.label = "atlas render encoder"

                // Set the region of the drawable to draw into.
                renderEncoder.setViewport(super.viewport)
                renderEncoder.setRenderPipelineState(pipelineState)
                renderEncoder.setVertexBuffer(vertexBuf,  offset: 0, index: VertexBufferIndex)
                renderEncoder.setVertexBuffer(uniformBuf, offset: 0, index: UniformBufferIndex)
                renderEncoder.setVertexBuffer(fcolorBuf,  offset: 0, index: FontColorBufferIndex)
                renderEncoder.setFragmentTexture(atlasTex, index: 0)

                // Draw the triangles.
                renderEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: vertexNum)

                // end of encoding
                renderEncoder.endEncoding()

                return renderEncoder
        }
}

