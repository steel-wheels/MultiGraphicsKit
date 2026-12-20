/*
 * @file MIMetalCoreView.swift
 * @description Define MIMetalCoreView class
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

import MultiUIKit
import MetalKit
import Metal
import Foundation

open class MIMetalCoreView: MICoreView
{
        #if os(OSX)
        @IBOutlet weak var mMetalView: MTKView!
        #else
        @IBOutlet weak var mMetalView: MTKView!
        #endif

        open override func setup() {
                setup(coreView: mMetalView)
                if let dev = MTLCreateSystemDefaultDevice() {
                        mMetalView.device = dev
                        mMetalView.colorPixelFormat = .bgra8Unorm
                } else {
                        NSLog("[Error] Failed to allocate device")
                }
        }

        public var metalView: MTKView { get {
                return mMetalView
        }}

        public var device: MTLDevice { get {
                if let dev = mMetalView.device {
                        return dev
                } else {
                        fatalError("No metal device")
                }
        }}

        public var currentDrawable : CAMetalDrawable? { get {
                return mMetalView.currentDrawable
        }}

        public var colorPixelFormat: MTLPixelFormat { get {
                return mMetalView.colorPixelFormat
        }}

        open override var backgroundColor: MIColor? {
                get { return super.backgroundColor }
                set(colp) {
                        super.backgroundColor = colp
                        if let col = colp {
                                clearColor = col
                        }
                }
        }

        private var clearColor: MIColor {
                get {
                        let src = mMetalView.clearColor
                        return MIColor(red:   src.red,
                                       green: src.green,
                                       blue:  src.blue,
                                       alpha: src.alpha)
                }
                set(col){
                        #if os(OSX)
                        if let rgb = col.usingColorSpace(.deviceRGB) {
                                mMetalView.clearColor = MTLClearColor(
                                        red:   rgb.redComponent,
                                        green: rgb.greenComponent,
                                        blue:  rgb.blueComponent,
                                        alpha: rgb.alphaComponent
                                )
                        } else {
                                NSLog("[Error] \(self) Failed to get RGB")
                        }
                        #else
                        NSLog("[Error] \(self) Not supported")
                        #endif
                }
        }

        public func setDelegate(delegate dlg: MTKViewDelegate) {
                mMetalView.delegate = dlg
        }

        public func setNeedsDisplay(_ needs: Bool) {
                mMetalView.enableSetNeedsDisplay = needs
        }
}

