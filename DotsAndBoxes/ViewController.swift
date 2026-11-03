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
    
    var page: Page!
    var isGameOver = false
    var pastBounds = CGRect.zero
    var whoseTurn: Player! {
        didSet {
            turnLabel.text = "\(whoseTurn.rawValue.capitalized)'s turn"
            if whoseTurn == .computer && !isGameOver {
//                computerMove()
            }
        }
    }

    @IBOutlet weak var pageView: PageView!
    @IBOutlet weak var turnLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        whoseTurn = .human
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        pageView.addGestureRecognizer(tap)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if view.bounds != pastBounds {
            let rows = Int(pageView.bounds.height / (Constant.dotSpacing)) - 1
            let cols = Int(pageView.bounds.width / (Constant.dotSpacing)) - 1
            page = Page(rows: rows, cols: cols)
            updateViewFromModel()
            pastBounds = view.bounds
        }
    }
    
    private func updateViewFromModel() {
        pageView.boxes = page.boxes
    }
    
    @objc private func handleTap(recognizer: UITapGestureRecognizer) {
//        guard whoseTurn == .human else { return }  // pws: uncomment after implementing computerTurn()
        
        let location = recognizer.location(in: pageView)
        let (dotA, dotB) = pageView.closestTwoDots(to: location)
        let boxClosed = page.setLineBetween(dotA: dotA, andDotB: dotB, for: whoseTurn, isToggle: true)
        updateViewFromModel()
        if !boxClosed {
            whoseTurn.next()
        }
    }
}
