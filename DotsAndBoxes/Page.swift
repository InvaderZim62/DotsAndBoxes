//
//  Page.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//
//  Page is the game model.
//

import Foundation

struct Page {
    var rows: Int
    var cols: Int
    var boxes: [[Box]]
    
    init(rows: Int = 0, cols: Int = 0) {
        self.rows = rows
        self.cols = cols
        boxes = Array(repeating: Array(repeating: Box(), count: cols), count: rows)
    }
    
    // set lines on boxes adjacent to the line formed by two dots
    // return true, if any box went from open to closed
    mutating func setLineBetween(dotA: RowCol, andDotB dotB: RowCol, for player: Player, isToggle: Bool) -> Bool {
        var didBoxClose = false
        if dotA.row == dotB.row {
            // horizontal line - set upper and lower boxes
            let minCol = min(dotA.col, dotB.col)
            let upperBox = RowCol(row: dotA.row - 1, col: minCol)
            let lowerBox = RowCol(row: dotA.row, col: minCol)
            if upperBox.row >= 0 {
                didBoxClose = setLineOn(.bottom, of: upperBox, for: player, isToggle: isToggle) || didBoxClose
            }
            if lowerBox.row < rows {
                // in next line, setBox must be to left of "||" or it won't be call if isBoxClosed is already true
                didBoxClose = setLineOn(.top, of: lowerBox, for: player, isToggle: isToggle) || didBoxClose
            }
        } else {
            // vertical line - set left and right boxes
            let minRow = min(dotA.row, dotB.row)
            let leftBox = RowCol(row: minRow, col: dotA.col - 1)
            let rightBox = RowCol(row: minRow, col: dotA.col)
            if leftBox.col >= 0 {
                didBoxClose = setLineOn(.right, of: leftBox, for: player, isToggle: isToggle) || didBoxClose
            }
            if rightBox.col < cols {
                didBoxClose = setLineOn(.left, of: rightBox, for: player, isToggle: isToggle) || didBoxClose
            }
        }
        return didBoxClose
    }
    
    // return true if box went from open to closed
    private mutating func setLineOn(_ side: Side, of box: RowCol, for player: Player, isToggle: Bool) -> Bool {
        let isOpenPast = !boxes[box.row][box.col].isClosed
        if isToggle {
            boxes[box.row][box.col].isLineOn[side] = !boxes[box.row][box.col].isLineOn[side]!
        } else {
            boxes[box.row][box.col].isLineOn[side] = true
        }
        let isClosedNow = boxes[box.row][box.col].isClosed
        boxes[box.row][box.col].owner = isClosedNow ? player : nil  // mark owner if box is closed
        return isOpenPast && isClosedNow
    }
}
