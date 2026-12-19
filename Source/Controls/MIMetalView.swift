/*
 * @file MIMetalView.swift
 * @description Define MIMetalView class
 * @par Copyright
 *   Copyright (C) 2024 Steel Wheels Project
 */

import  MultiUIKit
import  MultiDataKit
import  MetalKit
#if os(OSX)
import  AppKit
#else   // os(OSX)
import  UIKit
#endif  // os(OSX)

open class MIMetalView: MIInterfaceView, MTKViewDelegate
{
        private var mDevice:            MTLDevice?      = nil
        private var mDrawablePointSize: CGSize          = CGSize.zero
        private var mDrawablePixelSize: CGSize          = CGSize.zero

        open override func setup(frame frm: CGRect) {
                super.setup(nibName: "MIMetalCoreView", frameSize: frm.size, forClass: MIMetalView.self)

                let coreview = metalCoreView()
                coreview.setDelegate(delegate: self)
                mDevice = coreview.device
        }

        private func metalCoreView() -> MIMetalCoreView {
                if let core: MIMetalCoreView = super.coreView() {
                        return core
                } else {
                        fatalError("Failed to get core view")
                }
        }

        public var metalView: MTKView { get {
                return metalCoreView().metalView
        }}

        public var device: MTLDevice { get {
                if let dev = mDevice {
                        return dev
                } else {
                        fatalError("Failed to get device")
                }
        }}

        public var drawablePixelSize: CGSize { get {
                return mDrawablePixelSize
        }}

        public var colorPixelFormat: MTLPixelFormat { get {
                return metalView.colorPixelFormat
        }}

        public var clearColor: MIColor {
                get      { return metalCoreView().clearColor }
                set(col) { metalCoreView().clearColor = col }
        }

        public func setNeedsDisplay(_ needs: Bool) {
                let coreview = metalCoreView()
                coreview.setNeedsDisplay(needs)
        }

        #if os(OSX)
        open override func viewDidMoveToWindow() {
                NSLog("viewDidMoveToWindow")
                /* notify the initial size*/
                let coreview = metalCoreView()
                mtkView(coreview.metalView, drawableSizeWillChange: coreview.frame.size)
        }
        #endif

        /* Delegate function */
        open func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
                NSLog("\(#file) drawablePointSize(\(size.width), \(size.height))")
                mDrawablePointSize = size
                let pixsize = convertPointSizeToPixelSize(mDrawablePointSize)
                if pixsize.width != mDrawablePixelSize.width || pixsize.height != mDrawablePixelSize.height {
                        mDrawablePixelSize = pixsize
                        contentSizeUpdated(pointSize: mDrawablePointSize, pixelSize: mDrawablePixelSize)
                }
        }

        public func convertPointSizeToPixelSize(_ size: CGSize) -> CGSize {
                #if os(OSX)
                let coreview = metalCoreView()
                if let win = coreview.window {
                        let ptrect  = CGRect(origin: CGPoint.zero, size: size)
                        let pixrect = win.convertToBacking(ptrect)
                        return pixrect.size
                }
                #endif
                NSLog("[Error] Failed to get pixel size")
                return size
        }

        open func contentSizeUpdated(pointSize ptsize: CGSize, pixelSize pxsize: CGSize) {
        }

        /* Delegate function */
        open func draw(in view: MTKView) {
                //NSLog("\(#file) draw")
        }

        public func allocateTexture(image img: CGImage, options opts: [MTKTextureLoader.Option : Any]?) throws -> MTLTexture {
                let loader = MTKTextureLoader(device: self.device)
                return try loader.newTexture(cgImage: img, options: opts)
        }
}

