//
//  Route.swift
//  ScamShield
//
//  Every screen the NavigationStack can show. All links are value based and use one
//  path, like the NavigationStack(path:) pattern in week05 MovieFacts. Mixing
//  destination-based links with value-based links made SwiftUI push screens twice.
//

import Foundation

enum Route: Hashable {
    case check
    case history
    case howItWorks
    case result(ScamCheck)
}
