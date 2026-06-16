//
//  NetworkServiceTests.swift
//  CuckooRunningCuckooTests
//
//  Created by Manyuchi, Carrington C on 2026/06/16.
//

import Cuckoo
import Foundation
import XCTest
@testable import CuckooRunningCuckoo


@MainActor final class NetworkServiceTests: XCTestCase {
    
    var mockNetworkService: MockNetworkService!
    
    override func setUp() {
        super.setUp()
        mockNetworkService = MockNetworkService()
    }
    
    override func tearDown() {
        mockNetworkService = nil
        super.tearDown()
    }
    
    // MARK: - GET Request Tests
    
    func testGetEmployees_ReturnsEmployeesData() async throws {
        // Given
        let expectedEmployees = Employees(
            page: 1,
            perPage: 6,
            total: 12,
            totalPages: 2,
            data: [
                Employee(
                    id: 1,
                    email: "george.bluth@reqres.in",
                    firstName: "George",
                    lastName: "Bluth",
                    avatar: "https://reqres.in/img/faces/1-image.jpg"
                )
            ],
            support: Support(
                url: "https://reqres.in/#support-heading",
                text: "To keep ReqRes free, contributions towards server costs are appreciated!"
            )
        )
        
        // Stub the mock
        stub(mockNetworkService) { stub in
            when(stub.get(any())).thenReturn(expectedEmployees)
        }
        
        // When
        let result: Employees = try await mockNetworkService.get("/users")
        
        // Then
        XCTAssertEqual(result.page, expectedEmployees.page)
        XCTAssertEqual(result.data?.count, expectedEmployees.data?.count)
        
        // Verify the call was made
        let _: Cuckoo.__DoNotUse<(String), Employees> = verify(mockNetworkService).get(any())
    }
    
    func testGetSingleEmployee_ReturnsEmployee() async throws {
        // Given
        let expectedEmployee = Employee(
            id: 2,
            email: "janet.weaver@reqres.in",
            firstName: "Janet",
            lastName: "Weaver",
            avatar: "https://reqres.in/img/faces/2-image.jpg"
        )
        
        stub(mockNetworkService) { stub in
            when(stub.get(any())).thenReturn(expectedEmployee)
        }
        
        // When
        let result: Employee = try await mockNetworkService.get("/users/2")
        
        // Then
        XCTAssertEqual(result.id, expectedEmployee.id)
        XCTAssertEqual(result.fullName, "Janet Weaver")
        let _: Cuckoo.__DoNotUse<(String), Employee> = verify(mockNetworkService).get(any())
    }
    
    func testGetEmployees_ThrowsError() async {
        // Given
        stub(mockNetworkService) { stub in
            let matcher: Cuckoo.ProtocolStubThrowingFunction<(String), Employees, Error> = when(stub.get(any()))
            matcher.thenThrow(NetworkError.noInternetConnection(underlyingError: nil))
        }
        
        // When/Then
        do {
            let _: Employees = try await mockNetworkService.get("/users")
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }
    
    func testGetEmployees_ThrowsServerError() async {
        // Given
        let expectedError = NetworkError.serverError(statusCode: 500, message: "Internal Server Error")
        
        stub(mockNetworkService) { stub in
            let matcher: Cuckoo.ProtocolStubThrowingFunction<(String), Employees, Error> = when(stub.get(any()))
            matcher.thenThrow(expectedError)
        }
        
        // When/Then
        do {
            let _: Employees = try await mockNetworkService.get("/users")
            XCTFail("Expected error to be thrown")
        } catch let error as NetworkError {
            switch error {
            case .serverError(let code, let message):
                XCTAssertEqual(code, 500)
                XCTAssertEqual(message, "Internal Server Error")
            default:
                XCTFail("Wrong error type")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
    
    // MARK: - POST Request Tests
    
    func testPostLogin_SuccessfullyAuthenticates() async throws {
        // Given
        let loginRequest = LoginRequest(username: "eve.holt@reqres.in", password: "cityslicka")
        let expectedResponse = Login(token: "QpwL5tke4Pnpja7X4")
        
        stub(mockNetworkService) { stub in
            when(stub.post(any(LoginRequest.self), to: any())).thenReturn(expectedResponse)
        }
        
        // When
        let result: Login = try await mockNetworkService.post(loginRequest, to: "/login")
        
        // Then
        XCTAssertEqual(result.token, expectedResponse.token)
        let _: Cuckoo.__DoNotUse<(LoginRequest, String), Login> = verify(mockNetworkService).post(any(LoginRequest.self), to: any())
    }
    
    func testPostLogin_Failure() async {
        // Given
        let loginRequest = LoginRequest(username: "wrong@test.com", password: "wrong")
        let expectedError = NetworkError.serverError(statusCode: 401, message: "Authentication failed")
        
        stub(mockNetworkService) { stub in
            let matcher: Cuckoo.ProtocolStubThrowingFunction<(LoginRequest, String), Login, Error> = when(stub.post(any(LoginRequest.self), to: any()))
            matcher.thenThrow(expectedError)
        }
        
        // When/Then
        do {
            let _: Login = try await mockNetworkService.post(loginRequest, to: "/login")
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }
    
    func testPostCreateUser_SuccessfullyCreates() async throws {
        // Given
        let newUser = UpdateUserRequest(
            firstName: "John",
            lastName: "Doe",
            email: "john.doe@example.com"
        )
        let expectedResponse = Employee(
            id: 101,
            email: "john.doe@example.com",
            firstName: "John",
            lastName: "Doe",
            avatar: nil
        )
        
        stub(mockNetworkService) { stub in
            when(stub.post(any(UpdateUserRequest.self), to: any())).thenReturn(expectedResponse)
        }
        
        // When
        let result: Employee = try await mockNetworkService.post(newUser, to: "/users")
        
        // Then
        XCTAssertEqual(result.firstName, expectedResponse.firstName)
        XCTAssertEqual(result.email, expectedResponse.email)
        let _: Cuckoo.__DoNotUse<(UpdateUserRequest, String), Employee> = verify(mockNetworkService).post(any(UpdateUserRequest.self), to: any())
    }
    
    // MARK: - PUT Request Tests
    
    func testPutUpdateUser_SuccessfullyUpdates() async throws {
        // Given
        let updateRequest = UpdateUserRequest(
            firstName: "Jane",
            lastName: "Smith",
            email: "jane.smith@example.com"
        )
        let expectedResponse = Employee(
            id: 2,
            email: "jane.smith@example.com",
            firstName: "Jane",
            lastName: "Smith",
            avatar: "https://reqres.in/img/faces/2-image.jpg"
        )
        
        stub(mockNetworkService) { stub in
            when(stub.put(any(UpdateUserRequest.self), to: any())).thenReturn(expectedResponse)
        }
        
        // When
        let result: Employee = try await mockNetworkService.put(updateRequest, to: "/users/2")
        
        // Then
        XCTAssertEqual(result.firstName, "Jane")
        XCTAssertEqual(result.lastName, "Smith")
        let _: Cuckoo.__DoNotUse<(UpdateUserRequest, String), Employee> = verify(mockNetworkService).put(any(UpdateUserRequest.self), to: any())
    }
    
    func testPutUpdateUser_Failure() async {
        // Given
        let updateRequest = UpdateUserRequest(
            firstName: "Jane",
            lastName: "Smith",
            email: "jane.smith@example.com"
        )
        let expectedError = NetworkError.serverError(statusCode: 404, message: "User not found")
        
        stub(mockNetworkService) { stub in
            let matcher: Cuckoo.ProtocolStubThrowingFunction<(UpdateUserRequest, String), Employee, Error> = when(stub.put(any(UpdateUserRequest.self), to: any()))
            matcher.thenThrow(expectedError)
        }
        
        // When/Then
        do {
            let _: Employee = try await mockNetworkService.put(updateRequest, to: "/users/999")
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }
    
    // MARK: - DELETE Request Tests
    
    func testDeleteUser_SuccessfullyDeletes() async throws {
        // Given
        struct EmptyResponse: Decodable {}
        let expectedResponse = EmptyResponse()
        
        stub(mockNetworkService) { stub in
            when(stub.delete(any())).thenReturn(expectedResponse)
        }
        
        // When
        let _: EmptyResponse = try await mockNetworkService.delete("/users/2")
        
        // Then
        let _: Cuckoo.__DoNotUse<(String), EmptyResponse> = verify(mockNetworkService).delete(equal(to: "/users/2"))
    }
    
    // MARK: - Retry Tests
    
    func testGetWithRetry_ReturnsResult() async throws {
        // Given
        let expectedEmployees = Employees(
            page: 1,
            perPage: 6,
            total: 12,
            totalPages: 2,
            data: [],
            support: nil
        )
        
        stub(mockNetworkService) { stub in
            when(stub.getWithRetry(any(), retries: any())).thenReturn(expectedEmployees)
        }
        
        // When
        let result: Employees = try await mockNetworkService.getWithRetry("/users", retries: 3)
        
        // Then
        XCTAssertEqual(result.page, expectedEmployees.page)
        let _: Cuckoo.__DoNotUse<(String, Int), Employees> = verify(mockNetworkService).getWithRetry(any(), retries: any())
    }
    
    func testPostWithRetry_ReturnsResult() async throws {
        // Given
        let loginRequest = LoginRequest(username: "eve.holt@reqres.in", password: "cityslicka")
        let expectedResponse = Login(token: "QpwL5tke4Pnpja7X4")
        
        stub(mockNetworkService) { stub in
            when(stub.postWithRetry(any(LoginRequest.self), to: any(), retries: any()))
                .thenReturn(expectedResponse)
        }
        
        // When
        let result: Login = try await mockNetworkService.postWithRetry(loginRequest, to: "/login", retries: 3)
        
        // Then
        XCTAssertEqual(result.token, expectedResponse.token)
        let _: Cuckoo.__DoNotUse<(LoginRequest, String, Int), Login> = verify(mockNetworkService).postWithRetry(any(LoginRequest.self), to: any(), retries: any())
    }
}

// MARK: - Network Error Extension for Testing

extension NetworkError {
    var isRetryable: Bool {
        switch self {
        case .rateLimited, .noInternetConnection, .requestTimeout:
            return true
        default:
            return false
        }
    }
}
