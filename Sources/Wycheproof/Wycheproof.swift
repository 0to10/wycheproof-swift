//
//  Wycheproof.swift
//  Wycheproof
//
//  Copyright © 2026 0TO10 B.V. All rights reserved.
//

import Foundation


public enum Wycheproof {

    public static let bundle = Bundle.module

    public static func url(
        forResource name: String,
        withExtension ext: String = "json"
    ) -> URL? {

        bundle.url(
            forResource: name,
            withExtension: ext
        )
    }
}
