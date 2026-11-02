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
    
    private var lineEnds = [(RowCol, RowCol)]() { didSet { setNeedsDisplay() } }
    private var xOffset: CGFloat = 0  // offsets used to center grid
    private var yOffset: CGFloat = 0
    
    func toggleLineFrom(rowColA: RowCol, rowColB: RowCol) {
        if let index = lineEnds.firstIndex(where: { $0.0 == rowColA && $0.1 == rowColB }) {
            lineEnds.remove(at: index)
        } else if let index = lineEnds.firstIndex(where: { $0.0 == rowColB && $0.1 == rowColA }) {  // ends swapped
            lineEnds.remove(at: index)
        } else {
            lineEnds.append((rowColA, rowColB))
        }
    }
    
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
        for (rowColA, rowColB) in lineEnds {
            if let pointA = globalData.dotCenters[rowColA],
               let pointB = globalData.dotCenters[rowColB] {
                
                let line = UIBezierPath()
                line.move(to: pointA)
                line.addLine(to: pointB)
                UIColor.black.setStroke()
                line.lineWidth = 3
                line.stroke()
            }
        }
    }
}
