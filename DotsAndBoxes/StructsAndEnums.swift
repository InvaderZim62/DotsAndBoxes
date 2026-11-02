//
//  StructsAndEnums.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import Foundation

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
    var isSideLined: [Side: Bool] = [.top: false, .right: false, .bottom: false, .left: false]
    
    var description: String {
        "\(isSideLined[.top]!) \(isSideLined[.right]!) \(isSideLined[.bottom]!) \(isSideLined[.left]!)"
    }
}
