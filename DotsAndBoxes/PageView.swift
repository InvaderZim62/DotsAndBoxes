//
//  PageView.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import UIKit

class PageView: UIView {

    var rows = 0
    var cols = 0 { didSet { computeDotCenters(); setNeedsDisplay() } }
    var boxes = [[Box]]() { didSet { setNeedsDisplay() } }
    var dotCenters = [RowCol: CGPoint]()

    private var xOffset: CGFloat = 0  // offsets used to center grid
    private var yOffset: CGFloat = 0
    
    private func computeDotCenters() {
        xOffset = (bounds.width - (CGFloat(cols) * Constant.dotSpacing)) / 2
        yOffset = (bounds.height - (CGFloat(rows) * Constant.dotSpacing)) / 2
        for col in 0..<cols + 1 {
            for row in 0..<rows + 1 {
                let rowCol = RowCol(row: row, col: col)
                dotCenters[rowCol] = dotCenter(rowCol: rowCol)
            }
        }
    }
    
    private func dotCenter(rowCol: RowCol) -> CGPoint {
        return CGPoint(x: CGFloat(rowCol.col) * Constant.dotSpacing + xOffset,
                       y: CGFloat(rowCol.row) * Constant.dotSpacing + yOffset)
    }
    
    func closestTwoDots(to point: CGPoint) -> (RowCol, RowCol) {
        let dotCentersSortedByDistanceToPoint = dotCenters.sorted { $0.value.distance(to: point) < $1.value.distance(to: point) }
        let dotA = dotCentersSortedByDistanceToPoint[0].key
        let dotB = dotCentersSortedByDistanceToPoint[1].key
        return (dotA, dotB)
    }

    // MARK: - Drawing

    override func draw(_ rect: CGRect) {
        drawDots()
        drawLines()
    }
    
    private func drawDots() {
        for dotCenter in dotCenters.values {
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
        guard !boxes.isEmpty else { return }
        
        for row in 0..<rows {
            for col in 0..<cols {
                // top row, top line
                if row == 0, boxes[row][col].isSideLined[.top]! {
                    let dotA = RowCol(row: row, col: col)
                    let dotB = RowCol(row: row, col: col + 1)
                    drawLine(from: dotA, to: dotB)
                }
                // all boxes, bottom line
                if boxes[row][col].isSideLined[.bottom]! {
                    let dotA = RowCol(row: row + 1, col: col)
                    let dotB = RowCol(row: row + 1, col: col + 1)
                    drawLine(from: dotA, to: dotB)
                }
                // left column, left line
                if col == 0, boxes[row][col].isSideLined[.left]! {
                    let dotA = RowCol(row: row, col: col)
                    let dotB = RowCol(row: row + 1, col: col)
                    drawLine(from: dotA, to: dotB)
                }
                // all boxes, right line
                if boxes[row][col].isSideLined[.right]! {
                    let dotA = RowCol(row: row, col: col + 1)
                    let dotB = RowCol(row: row + 1, col: col + 1)
                    drawLine(from: dotA, to: dotB)
                }
            }
        }
    }
    
    private func drawLine(from dotA: RowCol, to dotB: RowCol) {
        if let pointA = dotCenters[dotA],
           let pointB = dotCenters[dotB] {
            
            let line = UIBezierPath()
            line.move(to: pointA)
            line.addLine(to: pointB)
            UIColor.black.setStroke()
            line.lineWidth = 3
            line.stroke()
        }
    }
}
