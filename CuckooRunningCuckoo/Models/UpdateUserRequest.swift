//
//  UpdateUserRequest.swift
//  CuckooRunningCuckoo
//
//  Created by Manyuchi, Carrington C on 2026/06/16.
//

import Foundation
struct UpdateUserRequest: Encodable {
    let firstName: String
    let lastName: String
    let email: String
}
