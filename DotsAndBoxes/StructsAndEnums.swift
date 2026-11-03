//
//  StructsAndEnums.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import Foundation

enum Player: String, CaseIterable {
    case human, computer
    
    var other: Player {
        self == .human ? .computer : .human
    }
}

struct RowCol: Hashable, CustomStringConvertible {
    var row: Int
    var col: Int
    
    var description: String {
        "(\(row), \(col))"
    }
}

enum Side {
     case top, right, bottom, left
}

struct Box: CustomStringConvertible {
    var isLineOn: [Side: Bool] = [.top: false, .right: false, .bottom: false, .left: false]  // usage: isSideLined[.right] = true
    var owner: Player?
    
    var isClosed: Bool {
        isLineOn.values.allSatisfy(\.self)
    }
    
    var description: String {
        "\(isLineOn[.top]!) \(isLineOn[.right]!) \(isLineOn[.bottom]!) \(isLineOn[.left]!)"
    }
}
