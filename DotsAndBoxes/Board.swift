//
//  Board.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import Foundation

struct Board {
    var rows = 0
    var cols = 0
    var cells = [[Cell]]()
    
    init(rows: Int = 0, cols: Int = 0) {
        self.rows = rows
        self.cols = cols
        cells = Array(repeating: Array(repeating: Cell(), count: cols), count: rows)
    }
}
