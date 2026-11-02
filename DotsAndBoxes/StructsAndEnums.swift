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
     case north, east, south, west
}

struct Cell: CustomStringConvertible {
    var isSideLined: [Side: Bool] = [.north: false, .east: false, .south: false, .west: false]
    
    var description: String {
        "\(isSideLined[.north]!) \(isSideLined[.east]!) \(isSideLined[.south]!) \(isSideLined[.west]!)"
    }
}
