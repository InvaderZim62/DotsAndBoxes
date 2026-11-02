//
//  HolePositions.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//
//  usage: let globalData = GlobalData.shared
//

import UIKit

class GlobalData: NSObject {
    
    static let shared = GlobalData()
    
    private override init() { }  // private to prevent: let globalData = GlobalData() (a non-shared instance)
    
    var boardRows = 0
    var boardCols = 0
    var dotCenters = [RowCol: CGPoint]()
}
