# Wycheproof for Swift

This repository "wraps" the excellent [Project Wycheproof](https://github.com/C2SP/wycheproof)
repository, and intends to make it easier to incorporate testing against known
attacks, specification inconsistencies, and other various implementation bugs
in Swift projects.

## Using Wycheproof for Swift

Wycheproof for Swift is available as a Swift Package Manager package. To use it,
add the following dependency in your `Package.swift`:

```swift
.package(url: "https://github.com/0to10/wycheproof-swift.git", branch: "main"),
```

and to your target, add `Wycheproof` to your dependencies (this will be `testTarget` in most cases):

```swift
.product(name: "Wycheproof", package: "wycheproof-swift")
```

You can then `import Wycheproof` to get access this projects functionality.
