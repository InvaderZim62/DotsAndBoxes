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
    var isSideLined: [Side: Bool] = [.top: false, .right: false, .bottom: false, .left: false]  // usage: isSideLined[.right] = true
    var owner: Player?
    
    var isClosed: Bool {
        isSideLined.values.allSatisfy(\.self)
    }
    
    var description: String {
        "\(isSideLined[.top]!) \(isSideLined[.right]!) \(isSideLined[.bottom]!) \(isSideLined[.left]!)"
    }
}
