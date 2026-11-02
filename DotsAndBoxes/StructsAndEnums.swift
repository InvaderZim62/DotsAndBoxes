//
//  StructsAndEnums.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import Foundation

struct RowCol: Hashable {
    var row: Int
    var col: Int
}

struct Cell {
    var isLineNorth = false
    var isLineEast = false
    var isLineSouth = false
    var isLineWest = false
}
