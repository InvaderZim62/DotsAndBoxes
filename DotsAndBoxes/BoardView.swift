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
    var cols = 0 { didSet { setNeedsDisplay() } }

    private var xOffset: CGFloat = 0
    private var yOffset: CGFloat = 0

    override func draw(_ rect: CGRect) {
        drawDots()
    }
    
    private func drawDots() {
        xOffset = (bounds.width - (CGFloat(cols - 1) * Constant.dotSpacing)) / 2  // offsets used to center grid
        yOffset = (bounds.height - (CGFloat(rows - 1) * Constant.dotSpacing)) / 2
        for col in 0..<cols {
            for row in 0..<rows {
                let rowCol = RowCol(row: row, col: col)
                let dotCenter = dotCenter(rowCol: rowCol)
                globaleData.dotCenters[rowCol] = dotCenter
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
    
    private func dotCenter(rowCol: RowCol) -> CGPoint {
        return CGPoint(x: CGFloat(rowCol.col) * Constant.dotSpacing + xOffset,
                       y: CGFloat(rowCol.row) * Constant.dotSpacing + yOffset)
    }
}
