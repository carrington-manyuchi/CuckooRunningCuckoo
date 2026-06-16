//
//  Employees.swift
//  CuckooRunningCuckoo
//
//  Created by Manyuchi, Carrington C on 2026/06/16.
//

import Foundation

// MARK: - Employees

struct Employees: Codable {
    let page, perPage, total, totalPages: Int?
    let data: [Employee]?
    let support: Support?

    enum CodingKeys: String, CodingKey {
        case page
        case perPage = "per_page"
        case total
        case totalPages = "total_pages"
        case data, support
    }
}

struct Employee: Codable, Hashable {
    let id: Int?
    let email: String?
    let firstName: String?
    let lastName: String?
    let avatar: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case firstName = "first_name"
        case lastName = "last_name"
        case avatar
    }
    
    var fullName: String {
        return "\(firstName ?? "") \(lastName ?? "")".trimmingCharacters(in: .whitespaces)
    }
}


// MARK: - Support

struct Support: Codable {
    let url: String?
    let text: String?
}
