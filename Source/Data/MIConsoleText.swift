/*
 * @file MIConsoleText.swift
 * @description Define MIConsoleText class
 * @par Copyright
 *   Copyright (C) 2026 Steel Wheels Project
 */

import MultiDataKit
import MultiUIKit
import Foundation
#if os(OSX)
import  AppKit
#else   // os(OSX)
import  UIKit
#endif  // os(OSX)

public struct MIConsoleCharacter
{
        public var character:   MIAsciiCharacter
        public var color:       MGFontColor

        public init(character c: Character, color col: MGFontColor){
                self.character = MIAsciiCharacter(character: c)
                self.color     = col
        }

        public init(asciiCode code: UInt8, color col: MGFontColor){
                self.character = MIAsciiCharacter(code: code)
                self.color     = col
        }

        public static func space(color col: MGFontColor) -> MIConsoleCharacter {
                return MIConsoleCharacter(asciiCode: MIAsciiCharacter.space, color: col)
        }

        public static func question(color col: MGFontColor) -> MIConsoleCharacter {
                return MIConsoleCharacter(asciiCode: MIAsciiCharacter.question, color: col)
        }
}

public class MIConsoleLine
{
        private var mLine:        Array<MIConsoleCharacter>

        public init(width value: Int, color col: MGFontColor){
                let space = MIConsoleCharacter.space(color: col)
                mLine = Array(repeating: space, count: value)
        }

        public var width: Int { get { return mLine.count }}

        public func put(column col: Int, character c: MIConsoleCharacter) {
                if col < mLine.count {
                        mLine[col] = c
                } else {
                        NSLog("\(MIConsoleLine.self): Column overflow")
                }
        }

        public func put(line srcline: MIConsoleLine){
                let width = min(mLine.count, srcline.mLine.count)
                for w in 0..<width {
                        mLine[w] = srcline.mLine[w]
                }
        }

        public func get(column col: Int) -> MIConsoleCharacter {
                if col < mLine.count {
                        return mLine[col]
                } else {
                        NSLog("\(MIConsoleLine.self): Column overflow")
                        return MIConsoleCharacter.question(color: MGFontColor.defaultColor)
                }
        }

        public func toString() -> String {
                var result: String = "\""
                for c in mLine {
                        result += String(c.character.character)
                }
                return result + "\""
        }

        public func resize(width newwidth: Int, color col: MGFontColor) {
                if newwidth > mLine.count {
                        let len   = newwidth - mLine.count
                        let space = MIConsoleCharacter.space(color: col)
                        for _ in 0..<len {
                                mLine.append(space)
                        }
                } else if newwidth < mLine.count {
                        mLine.removeLast(mLine.count - newwidth)
                }
        }
}

open class MIConsoleText
{
        private var mLines:             Array<MIConsoleLine>
        private var mDefaultColor:      MGFontColor

        public var width: Int { get {
                if mLines.count > 0 {
                        return mLines[0].width
                } else {
                        return 0
                }
        }}

        public var height: Int { get { return mLines.count }}

        public init(width: Int, height: Int) {
                mLines          = []
                mDefaultColor   = MGFontColor(foregroundColor: MGColor.black.rgba,
                                              backgroundColor: MGColor.black.rgba)
                for _ in 0..<height {
                        mLines.append(MIConsoleLine(width: width, color: mDefaultColor))
                }
        }

        public func set(backgroundColor bgcol: MGColor) {
                mDefaultColor = MGFontColor(foregroundColor: bgcol.rgba, backgroundColor: bgcol.rgba)
        }

        public func toString() -> String {
                var result: String = ""
                for line in mLines {
                        result += line.toString() + "\n"
                }
                return result
        }

        open func resize(width newwidth:Int, height newheight: Int) {
                if newheight > mLines.count {
                        resize(width: newwidth)
                        let delta = newheight - mLines.count // > 0
                        for _ in 0..<delta {
                                mLines.append(MIConsoleLine(width: newwidth, color: mDefaultColor))
                        }
                } else if newheight < mLines.count {
                        let delta = mLines.count - newheight // > 0
                        mLines.removeLast(delta)
                        resize(width: newwidth)
                } else { // newheight == mLines.count
                        resize(width: newwidth)
                }
        }

        private func resize(width newwidth:Int) {
                for line in mLines {
                        line.resize(width: newwidth, color: mDefaultColor)
                }
        }

        public func put(row: Int, column: Int, character c: Character, color col: MGFontColor) {
                if row < mLines.count {
                        mLines[row].put(column: column, character: MIConsoleCharacter(character: c, color: col))
                } else {
                        NSLog("\(MIConsoleText.self): Row overflow")
                }
        }

        public func get(row: Int, column: Int) -> MIConsoleCharacter {
                if row < mLines.count {
                        return mLines[row].get(column: column)
                } else {
                        NSLog("\(MIConsoleText.self): Row overflow")
                        return MIConsoleCharacter.question(color: MGFontColor.defaultColor)
                }
        }

        public func line(at row: Int) -> MIConsoleLine? {
                if row < mLines.count {
                        return mLines[row]
                } else {
                        return nil
                }
        }
}

