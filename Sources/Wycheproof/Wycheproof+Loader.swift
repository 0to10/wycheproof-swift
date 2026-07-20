//
//  Wycheproof+Loader.swift
//  Wycheproof
//
//  Copyright © 2026 0TO10 B.V. All rights reserved.
//

import Foundation


extension Wycheproof {

    public static func load<T: Decodable>(
        _ type: T.Type = T.self,
        named name: String,
    ) throws -> T {
        guard let url: URL = url(forResource: name) else {
            throw Error.fileNotFound(name)
        }

        let data: Data = try Data(contentsOf: url)

        return try JSONDecoder().decode(T.self, from: data)
    }

    public static func loadTests<T: Test>(
        _ type: T.Type = T.self,
        named name: String,
    ) throws -> [T] {
        try load(TestFile<T>.self, named: name).tests()
    }

    private static func url(
        forResource name: String,
        withExtension ext: String = "json"
    ) -> URL? {
        bundle.url(
            forResource: name,
            withExtension: ext
        )
    }

}
