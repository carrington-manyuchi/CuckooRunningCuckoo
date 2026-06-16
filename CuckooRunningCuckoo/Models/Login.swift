//
//  Login.swift
//  CuckooRunningCuckoo
//
//  Created by Manyuchi, Carrington C on 2026/06/16.
//

import Foundation


// MARK: - Login DTOs (Data Transfer Objects)
struct LoginRequest: Encodable {
    let username: String
    let password: String
}

// MARK: - Login
struct Login: Codable {
    let token: String
}
