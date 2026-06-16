//
//  UserColor.swift
//  CuckooRunningCuckoo
//
//  Created by Manyuchi, Carrington C on 2026/06/16.
//

import Foundation

// MARK: - UserColor
struct UserColor: Codable {
    let page: Int
    let perPage: Int
    let total: Int
    let totalPages: Int
    let data: [ColorResponse]
    let support: Support?
}

// MARK: - ColorResponse
struct ColorResponse: Codable, Identifiable {
    let id: Int
    let name: String
    let year: Int
    let color: String
    let pantoneValue: String
}
