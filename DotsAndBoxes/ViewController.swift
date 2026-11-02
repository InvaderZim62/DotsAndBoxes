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
    
    private func updateViewFromModel() {
        boardView.cells = board.cells
    }
    
    @objc private func handleTap(recognizer: UITapGestureRecognizer) {
        let location = recognizer.location(in: boardView)
        let (dotA, dotB) = boardView.closestTwoDots(to: location)
        board.toggleLineBetween(dotA: dotA, andDotB: dotB)
        updateViewFromModel()
    }
}
