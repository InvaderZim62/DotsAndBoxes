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
    
    mutating func setLineBetween(dotA: RowCol, andDotB dotB: RowCol, isToggle: Bool) {
        if dotA.row == dotB.row {
            // horizontal line
            let minCol = min(dotA.col, dotB.col)
            let upperBox = RowCol(row: dotA.row - 1, col: minCol)
            let lowerBox = RowCol(row: dotA.row, col: minCol)
            if upperBox.row >= 0 {
                if isToggle {
                    toggleBox(upperBox, side: .bottom)
                } else {
                    setBox(upperBox, side: .bottom)
                }
                print("upper box: \(upperBox), isSideLined (top, right, bottom, left): \(boxes[upperBox.row][upperBox.col])")
            }
            if lowerBox.row < rows {
                if isToggle {
                    toggleBox(lowerBox, side: .top)
                } else {
                    setBox(lowerBox, side: .top)
                }
                print("lower box: \(lowerBox), isSideLined (top, right, bottom, left): \(boxes[lowerBox.row][lowerBox.col])")
            }
        } else {
            // vertical line
            let minRow = min(dotA.row, dotB.row)
            let leftBox = RowCol(row: minRow, col: dotA.col - 1)
            let rightBox = RowCol(row: minRow, col: dotA.col)
            if leftBox.col >= 0 {
                if isToggle {
                    toggleBox(leftBox, side: .right)
                } else {
                    setBox(leftBox, side: .right)
                }
                print("left box: \(leftBox), isSideLined (top, right, bottom, left): \(boxes[leftBox.row][leftBox.col])")
            }
            if rightBox.col < cols {
                if isToggle {
                    toggleBox(rightBox, side: .left)
                } else {
                    setBox(rightBox, side: .left)
                }
                print("right box: \(rightBox), isSideLined (top, right, bottom, left): \(boxes[rightBox.row][rightBox.col])")
            }
        }
    }
    
    private mutating func toggleBox(_ box: RowCol, side: Side) {
        boxes[box.row][box.col].isSideLined[side] = !boxes[box.row][box.col].isSideLined[side]!
    }
    
    private mutating func setBox(_ box: RowCol, side: Side) {
        boxes[box.row][box.col].isSideLined[side] = true
    }
}
