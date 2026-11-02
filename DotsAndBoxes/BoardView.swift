//
//  BoardView.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import UIKit

class BoardView: UIView {
    
    let globaleData = GlobalData.shared

    var rows = 0
    var cols = 0 { didSet { computeDotCenters(); setNeedsDisplay() } }

    private var xOffset: CGFloat = 0  // offsets used to center grid
    private var yOffset: CGFloat = 0
    
    private func computeDotCenters() {
        xOffset = (bounds.width - (CGFloat(cols - 1) * Constant.dotSpacing)) / 2
        yOffset = (bounds.height - (CGFloat(rows - 1) * Constant.dotSpacing)) / 2
        for col in 0..<cols {
            for row in 0..<rows {
                let rowCol = RowCol(row: row, col: col)
                globaleData.dotCenters[rowCol] = dotCenter(rowCol: rowCol)
            }
        }
    }
    
    private func dotCenter(rowCol: RowCol) -> CGPoint {
        return CGPoint(x: CGFloat(rowCol.col) * Constant.dotSpacing + xOffset,
                       y: CGFloat(rowCol.row) * Constant.dotSpacing + yOffset)
    }

    override func draw(_ rect: CGRect) {
        drawDots()
    }
    
    private func drawDots() {
        for dotCenter in globaleData.dotCenters.values {
            let circle = UIBezierPath(arcCenter: dotCenter,
                                      radius: Constant.dotRadius,
                                      startAngle: 0,
                                      endAngle: .pi * 2,
                                      clockwise: true)
            UIColor.black.setFill()
            circle.fill()
        }
    }
}
