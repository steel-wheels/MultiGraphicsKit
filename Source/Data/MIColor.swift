/*
 * @file MGColor.swift
 * @description Extend MGColor structure
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

import MultiUIKit
import Foundation
#if os(OSX)
import  AppKit
#else   // os(OSX)
import  UIKit
#endif  // os(OSX)

public extension MGColor
{
        static var black:   MGColor { get { return MGColor(rgba: SIMD4<Float>(0.0, 0.0, 0.0, 1.0)) }}
        static var white:   MGColor { get { return MGColor(rgba: SIMD4<Float>(1.0, 1.0, 1.0, 1.0)) }}
        static var red:     MGColor { get { return MGColor(rgba: SIMD4<Float>(1.0, 0.0, 0.0, 1.0)) }}
        static var green:   MGColor { get { return MGColor(rgba: SIMD4<Float>(0.0, 1.0, 0.0, 1.0)) }}
        static var blue:    MGColor { get { return MGColor(rgba: SIMD4<Float>(0.0, 0.0, 1.0, 1.0)) }}
        static var cyan:    MGColor { get { return MGColor(rgba: SIMD4<Float>(0.0, 1.0, 1.0, 1.0)) }}
        static var magenta: MGColor { get { return MGColor(rgba: SIMD4<Float>(1.0, 0.0, 1.0, 1.0)) }}
        static var yellow:  MGColor { get { return MGColor(rgba: SIMD4<Float>(1.0, 1.0, 0.0, 1.0)) }}

        static func from(color col: MIColor) -> MGColor {
                #if os(OSX)
                if let rgb = col.usingColorSpace(.deviceRGB) {
                        let rgba: SIMD4<Float> = [
                                Float(rgb.redComponent),
                                Float(rgb.greenComponent),
                                Float(rgb.blueComponent),
                                Float(rgb.alphaComponent)
                        ]
                        return MGColor(rgba: rgba)
                } else {
                        NSLog("[Error] Failed to convert to RGB")
                        return MGColor(rgba: [0.0, 0.0, 0.0, 0.0])
                }
                #else
                NSLog("[Error] Failed to convert to RGB")
                return MGColor(rgba: [0.0, 0.0, 0.0, 0.0])
                #endif
        }
}

public extension MGFontColor
{
        static var defaultColor: MGFontColor { get {
                return MGFontColor(foregroundColor: MGColor.black.rgba, backgroundColor: MGColor.white.rgba)
        }}

        static func from(foregroundColor fcol: MIColor, backgroundColor bcol: MIColor) -> MGFontColor {
                let f = MGColor.from(color: fcol)
                let b = MGColor.from(color: bcol)
                return MGFontColor(foregroundColor: f.rgba, backgroundColor: b.rgba)
        }
}

