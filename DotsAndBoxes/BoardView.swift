//
//  BoardView.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import UIKit

class BoardView: UIView {
    
    let globalData = GlobalData.shared

    var rows = 0
    var cols = 0 { didSet { computeDotCenters(); setNeedsDisplay() } }
    var cells = [[Cell]]() { didSet { setNeedsDisplay() } }
    
    private var xOffset: CGFloat = 0  // offsets used to center grid
    private var yOffset: CGFloat = 0
    
    private func computeDotCenters() {
        xOffset = (bounds.width - (CGFloat(cols) * Constant.dotSpacing)) / 2
        yOffset = (bounds.height - (CGFloat(rows) * Constant.dotSpacing)) / 2
        for col in 0..<cols + 1 {
            for row in 0..<rows + 1 {
                let rowCol = RowCol(row: row, col: col)
                globalData.dotCenters[rowCol] = dotCenter(rowCol: rowCol)
            }
        }
    }
    
    private func dotCenter(rowCol: RowCol) -> CGPoint {
        return CGPoint(x: CGFloat(rowCol.col) * Constant.dotSpacing + xOffset,
                       y: CGFloat(rowCol.row) * Constant.dotSpacing + yOffset)
    }

    override func draw(_ rect: CGRect) {
        drawDots()
        drawLines()
    }
    
    private func drawDots() {
        for dotCenter in globalData.dotCenters.values {
            let circle = UIBezierPath(arcCenter: dotCenter,
                                      radius: Constant.dotRadius,
                                      startAngle: 0,
                                      endAngle: .pi * 2,
                                      clockwise: true)
            UIColor.black.setFill()
            circle.fill()
        }
    }
    
    private func drawLines() {
        guard !cells.isEmpty else { return }
        for row in 0..<rows {
            for col in 0..<cols {
                // top row, top line
                if row == 0, cells[row][col].isSideLined[.north]! {
                    let dotA = RowCol(row: row, col: col)
                    let dotB = RowCol(row: row, col: col + 1)
                    drawLine(from: dotA, to: dotB)
                }
                // all cells, bottom line
                if cells[row][col].isSideLined[.south]! {
                    let dotA = RowCol(row: row + 1, col: col)
                    let dotB = RowCol(row: row + 1, col: col + 1)
                    drawLine(from: dotA, to: dotB)
                }
                // left column, left line
                if col == 0, cells[row][col].isSideLined[.west]! {
                    let dotA = RowCol(row: row, col: col)
                    let dotB = RowCol(row: row + 1, col: col)
                    drawLine(from: dotA, to: dotB)
                }
                // all cells, right line
                if cells[row][col].isSideLined[.east]! {
                    let dotA = RowCol(row: row, col: col + 1)
                    let dotB = RowCol(row: row + 1, col: col + 1)
                    drawLine(from: dotA, to: dotB)
                }
            }
        }
    }
    
    private func drawLine(from dotA: RowCol, to dotB: RowCol) {
        if let pointA = globalData.dotCenters[dotA],
           let pointB = globalData.dotCenters[dotB] {
            
            let line = UIBezierPath()
            line.move(to: pointA)
            line.addLine(to: pointB)
            UIColor.black.setStroke()
            line.lineWidth = 3
            line.stroke()
        }
    }
}
