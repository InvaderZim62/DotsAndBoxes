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
    
    mutating func toggleLineBetween(dotA: RowCol, andDotB dotB: RowCol) {
        if dotA.row == dotB.row {
            // horizontal line
            let minCol = min(dotA.col, dotB.col)
            let upperCell = RowCol(row: dotA.row - 1, col: minCol)
            let lowerCell = RowCol(row: dotA.row, col: minCol)
            if upperCell.row >= 0 {
                toggleCell(upperCell, side: .south)
                print("upper cell: \(upperCell), isSideLined (N, E, S, W): \(cells[upperCell.row][upperCell.col])")
            }
            if lowerCell.row < rows {
                toggleCell(lowerCell, side: .north)
                print("lower cell: \(lowerCell), isSideLined (N, E, S, W): \(cells[lowerCell.row][lowerCell.col])")
            }
        } else {
            // vertical line
            let minRow = min(dotA.row, dotB.row)
            let leftCell = RowCol(row: minRow, col: dotA.col - 1)
            let rightCell = RowCol(row: minRow, col: dotA.col)
            if leftCell.col >= 0 {
                toggleCell(leftCell, side: .east)
                print("left cell: \(leftCell), isSideLined (N, E, S, W): \(cells[leftCell.row][leftCell.col])")
            }
            if rightCell.col < cols {
                toggleCell(rightCell, side: .west)
                print("right cell: \(rightCell), isSideLined (N, E, S, W): \(cells[rightCell.row][rightCell.col])")
            }
        }
    }
    
    private mutating func toggleCell(_ cell: RowCol, side: Side) {
        cells[cell.row][cell.col].isSideLined[side] = !cells[cell.row][cell.col].isSideLined[side]!
    }
}
