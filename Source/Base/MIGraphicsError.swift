/*
 * @file MIGraphicsError.swift
 * @description Define MIGraphicsError
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

import Foundation

public enum MIGraphicsError: Error {
        case nullObject
        case objectAllocationFailure(String)    // class name
        case noImageFile(String)                // path of the file
        case invalidSize
        case convertFailed

        public var localizedDescription: String { get {
                let result: String
                switch self {
                case .nullObject:
                        result = "Null object access"
                case .objectAllocationFailure(let clsname):
                        result = "Failed to allocate \(clsname)"
                case .noImageFile(let path):
                        result = "No image file: \(path)"
                case .invalidSize:
                        result = "Invalid size"
                case .convertFailed:
                        result = "Failed to convert"
                }
                return result
        }}
}

