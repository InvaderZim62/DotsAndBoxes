//
//  PageView.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import UIKit

class PageView: UIView {

    var mostRecentMove: Move!
    var boxes = [[Box]]() {  // usage: boxes[row][col]
        didSet {
            if dotCenters.isEmpty { computeDotCenters() }
            if ownerLabels.isEmpty { createLabels() }  // call after computeDotCenters computes offsets
            setNeedsDisplay()
        }
    }
    var ownerLabels = [RowCol: UILabel]()
    var dotCenters = [RowCol: CGPoint]()  // one more row and column than boxes

    private var xOffset: CGFloat = 0  // offsets used to center grid
    private var yOffset: CGFloat = 0

    private func computeDotCenters() {
        xOffset = (bounds.width - (CGFloat(boxes[0].count) * Constant.dotSpacing)) / 2
        yOffset = (bounds.height - (CGFloat(boxes.count) * Constant.dotSpacing)) / 2
        
        for row in 0..<boxes.count + 1 {
            for col in 0..<boxes[0].count + 1 {
                let rowCol = RowCol(row: row, col: col)
                dotCenters[rowCol] = dotCenterFor(rowCol: rowCol)
            }
        }
    }
    
    private func dotCenterFor(rowCol: RowCol) -> CGPoint {
        return CGPoint(x: CGFloat(rowCol.col) * Constant.dotSpacing + xOffset,
                       y: CGFloat(rowCol.row) * Constant.dotSpacing + yOffset)
    }
    
    // rowCol is upper left corner of box
    private func boxCenterFor(rowCol: RowCol) -> CGPoint {
        return CGPoint(x: (CGFloat(rowCol.col) + 0.5) * Constant.dotSpacing + xOffset,
                       y: (CGFloat(rowCol.row) + 0.5) * Constant.dotSpacing + yOffset)
    }

    private func createLabels() {
        for row in 0..<boxes.count {
            for col in 0..<boxes[0].count {
                let rowCol = RowCol(row: row, col: col)
                let label = UILabel()  // position set in updateOwnerLabels, below
                label.font = .boldSystemFont(ofSize: Constant.dotSpacing / 2)
                ownerLabels[rowCol] = label
                addSubview(label)
            }
        }
    }
    
    private func updateOwnerLabels() {
        for row in 0..<boxes.count {
            for col in 0..<boxes[0].count {
                let rowCol = RowCol(row: row, col: col)
                let label = ownerLabels[rowCol]!
                switch boxes[row][col].owner {
                case .none: label.text = ""
                case .human: label.text = "P"
                case .computer: label.text = "C"
                }
                label.sizeToFit()
                label.center = boxCenterFor(rowCol: rowCol)
            }
        }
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
        drawBoxes()
        drawMostRecentMove()
        updateOwnerLabels()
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
    
    private func drawBoxes() {
        for row in 0..<boxes.count {
            for col in 0..<boxes[0].count {
                drawBox(at: row, col, color: .black)
            }
        }
    }
    
    private func drawMostRecentMove() {
        guard let mostRecentMove else { return }
        drawBox(at: mostRecentMove.boxRowCol.row, mostRecentMove.boxRowCol.col, onlyDrawSide: mostRecentMove.side, color: .red)
    }
    
    private func drawBox(at row: Int, _ col: Int, onlyDrawSide: Side? = nil, color: UIColor) {
        let box = boxes[row][col]
        // top row, top line
        if row == 0, box.isLineOn[.top]! && onlyDrawSide == nil || onlyDrawSide == .top {
            let dotA = RowCol(row: row, col: col)
            let dotB = RowCol(row: row, col: col + 1)
            drawLine(from: dotA, to: dotB, color: color)
        }
        // all boxes, bottom line
        if box.isLineOn[.bottom]! && onlyDrawSide == nil || onlyDrawSide == .bottom {
            let dotA = RowCol(row: row + 1, col: col)
            let dotB = RowCol(row: row + 1, col: col + 1)
            drawLine(from: dotA, to: dotB, color: color)
        }
        // left column, left line
        if col == 0, box.isLineOn[.left]! && onlyDrawSide == nil || onlyDrawSide == .left {
            let dotA = RowCol(row: row, col: col)
            let dotB = RowCol(row: row + 1, col: col)
            drawLine(from: dotA, to: dotB, color: color)
        }
        // all boxes, right line
        if box.isLineOn[.right]! && onlyDrawSide == nil || onlyDrawSide == .right {
            let dotA = RowCol(row: row, col: col + 1)
            let dotB = RowCol(row: row + 1, col: col + 1)
            drawLine(from: dotA, to: dotB, color: color)
        }
    }
    
    private func drawLine(from dotA: RowCol, to dotB: RowCol, color: UIColor) {
        if let pointA = dotCenters[dotA],
           let pointB = dotCenters[dotB] {
            
            let line = UIBezierPath()
            line.move(to: pointA)
            line.addLine(to: pointB)
            color.setStroke()
            line.lineWidth = Constant.lineWidth
            line.stroke()
        }
    }
}
