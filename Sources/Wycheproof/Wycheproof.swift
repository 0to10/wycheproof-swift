//
//  Wycheproof.swift
//  Wycheproof
//
//  Copyright © 2026 0TO10 B.V. All rights reserved.
//

import Foundation


public enum Wycheproof {

    public static let bundle = Bundle.module

    public enum Error: Swift.Error {
        case fileNotFound(String)
    }

    public protocol Test: Decodable, Sendable {
        var tcId: Int { get }
        var comment: String? { get }
        var result: TestResult { get }
        var flags: [String] { get }
    }

    public struct TestFile<T: Test>: Decodable {
        public let algorithm: String
        public let generatorVersion: String?
        public let numberOfTests: Int?
        public let header: [String]?
        public let notes: [String: Note]?
        public let schema: String?
        public let testGroups: [TestGroup<T>]

        public func tests() -> [T] {
            return testGroups.flatMap(\.tests)
        }
    }

    public struct Note: Decodable {
        public let bugType: String
        public let description: String?
        public let effect: String?
        public let links: [String]?
        public let cves: [String]?
    }

    public struct TestGroup<T: Test>: Decodable {
        public let type: String?
        public let tests: [T]

        public let keySize: Int?
        public let tagSize: Int?
        public let ivSize: Int?
        public let curve: String?
        public let encoding: String?
    }

    public enum TestResult: String, Decodable, Sendable {
        case valid = "valid"
        case invalid = "invalid"
        case acceptable = "acceptable"
    }

}
