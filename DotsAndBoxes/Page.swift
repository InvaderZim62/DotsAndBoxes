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
    
    // set .isSideLined[side] for boxes adjacent to the line formed by two dots
    mutating func setLineBetween(dotA: RowCol, andDotB dotB: RowCol, for player: Player, isToggle: Bool) {
        if dotA.row == dotB.row {
            // horizontal line - set upper and lower boxes
            let minCol = min(dotA.col, dotB.col)
            let upperBox = RowCol(row: dotA.row - 1, col: minCol)
            let lowerBox = RowCol(row: dotA.row, col: minCol)
            if upperBox.row >= 0 {
                setBox(upperBox, side: .bottom, isToggle: isToggle)
            }
            if lowerBox.row < rows {
                setBox(lowerBox, side: .top, isToggle: isToggle)
            }
        } else {
            // vertical line - set left and right boxes
            let minRow = min(dotA.row, dotB.row)
            let leftBox = RowCol(row: minRow, col: dotA.col - 1)
            let rightBox = RowCol(row: minRow, col: dotA.col)
            if leftBox.col >= 0 {
                setBox(leftBox, side: .right, isToggle: isToggle)
            }
            if rightBox.col < cols {
                setBox(rightBox, side: .left, isToggle: isToggle)
            }
        }
        markClosedBoxesFor(player: player)
    }
    
    private mutating func setBox(_ box: RowCol, side: Side, isToggle: Bool) {
        if isToggle {
            boxes[box.row][box.col].isSideLined[side] = !boxes[box.row][box.col].isSideLined[side]!
        } else {
            boxes[box.row][box.col].isSideLined[side] = true
        }
    }
    
    mutating func markClosedBoxesFor(player: Player) {
        for row in 0..<rows {
            for col in 0..<cols {
                let box = boxes[row][col]
                if box.owner == nil, box.isClosed {
                    boxes[row][col].owner = player
                }
            }
        }
    }
}
