//
//  BoardView.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import UIKit

struct BoardConst {
    static let dotRadius: CGFloat = 3
    static let dotSpacing: CGFloat = 40
}

class BoardView: UIView {
    
    override func draw(_ rect: CGRect) {
        drawDots()
    }
    
    private func drawDots() {
        let width = bounds.width
        let height = bounds.height
        
        let cols = Int(width / (BoardConst.dotSpacing))
        let rows = Int(height / (BoardConst.dotSpacing))
        
        let xOffset = (width - (CGFloat(cols - 1) * BoardConst.dotSpacing)) / 2  // offsets used to center grid
        let yOffset = (height - (CGFloat(rows - 1) * BoardConst.dotSpacing)) / 2
        
        for col in 0..<cols {
            for row in 0..<rows {
                let dotCenter = CGPoint(x: CGFloat(col) * BoardConst.dotSpacing + xOffset,
                                        y: CGFloat(row) * BoardConst.dotSpacing + yOffset)
                let circle = UIBezierPath(arcCenter: dotCenter,
                                          radius: BoardConst.dotRadius,
                                          startAngle: 0,
                                          endAngle: .pi * 2,
                                          clockwise: true)
                UIColor.black.setFill()
                circle.fill()
            }
        }
    }
}
