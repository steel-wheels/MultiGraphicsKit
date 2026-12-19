/*
 * @file MGColor.swift
 * @description Extend MGColor structure
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

import Foundation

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
}

public extension MGFontColor
{
        static var defaultColor: MGFontColor { get {
                return MGFontColor(foregroundColor: MGColor.white.rgba, backgroundColor: MGColor.black.rgba)
        }}
}

