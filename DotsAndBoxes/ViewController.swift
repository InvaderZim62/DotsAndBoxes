//
//  ViewController.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import UIKit

struct Constant {
    static let dotRadius: CGFloat = 3
    static let dotSpacing: CGFloat = 40
}

class ViewController: UIViewController {
    
    let globalData = GlobalData.shared
    
    var board: Board!

    @IBOutlet weak var boardView: BoardView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        boardView.addGestureRecognizer(tap)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        print("viewDidLayoutSubviews")
        let rows = Int(boardView.bounds.height / (Constant.dotSpacing)) - 1
        let cols = Int(boardView.bounds.width / (Constant.dotSpacing)) - 1
        board = Board(rows: rows, cols: cols)
        boardView.rows = rows
        boardView.cols = cols  // set cols after rows, to run its didSet
    }
    
    @objc private func handleTap(recognizer: UITapGestureRecognizer) {
        let location = recognizer.location(in: boardView)
        let (rowColA, rowColB) = closestTwoRowCols(to: location)
        boardView.toggleLineFrom(rowColA: rowColA, rowColB: rowColB)  // pws: need to update model, rather than boardView directly
    }
    
    private func closestTwoRowCols(to point: CGPoint) -> (RowCol, RowCol) {
        let dotCentersSortedByDistanceToPoint = globalData.dotCenters.sorted { $0.value.distance(to: point) < $1.value.distance(to: point) }
        let closestRowCol = dotCentersSortedByDistanceToPoint[0].key
        let secondClosestRowCol = dotCentersSortedByDistanceToPoint[1].key
        return (closestRowCol, secondClosestRowCol)
    }
}
