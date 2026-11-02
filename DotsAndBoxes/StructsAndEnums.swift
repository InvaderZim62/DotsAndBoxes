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

struct Cell {
    var isLineNorth = false
    var isLineEast = false
    var isLineSouth = false
    var isLineWest = false
}
