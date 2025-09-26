//
//  CustomForm.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller

struct CustomForm: Identifiable {
    let id = UUID()
    let name: String
    let questions: [Question]
    let gradient: [Color]
}
