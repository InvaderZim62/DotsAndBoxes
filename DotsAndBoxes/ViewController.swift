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

enum WhoseTurn {
    case human, computer
}

class ViewController: UIViewController {
    
    var page: Page!
    var whoseTurn: WhoseTurn!

    @IBOutlet weak var pageView: PageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        whoseTurn = .human
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        pageView.addGestureRecognizer(tap)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        print("viewDidLayoutSubviews")
        let rows = Int(pageView.bounds.height / (Constant.dotSpacing)) - 1
        let cols = Int(pageView.bounds.width / (Constant.dotSpacing)) - 1
        page = Page(rows: rows, cols: cols)
        updateViewFromModel()
    }
    
    private func updateViewFromModel() {
        pageView.boxes = page.boxes
    }
    
    @objc private func handleTap(recognizer: UITapGestureRecognizer) {
        let location = recognizer.location(in: pageView)
        let (dotA, dotB) = pageView.closestTwoDots(to: location)
        page.setLineBetween(dotA: dotA, andDotB: dotB, isToggle: false)
        updateViewFromModel()
    }
}
