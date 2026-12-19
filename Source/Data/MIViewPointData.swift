/*
 * @file MIViewPointData.swift
 * @description Define data types for ViewPoint
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

import MultiDataKit
import Metal
import Foundation

public extension MGViewPoint2D
{
        static func makeViewPoint2D(viewPortSize size: CGSize) -> MGViewPoint2D {
                let viewportSize: vector_uint2 = vector_uint2(UInt32(size.width), UInt32(size.height))
                return MGViewPoint2D(viewportSize: viewportSize)
        }
}

