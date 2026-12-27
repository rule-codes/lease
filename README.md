# lease

A hold on a due row that ends by itself, and attempts numbered in order, over any ISO 9075 database.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/lease", branch: "main")`
- `.product(name: "Lease", package: "lease")`
- `.product(name: "Lease Test Support", package: "lease")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Lease` (library)
- `Lease Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Lease

- `Lease` (enum)
- `Lease.Attempt` (protocol)
- `Lease.Attempted` (protocol)
- `Lease.Refusal` (enum)
- `Lease.Stamp` (typealias)
- `Lease.Table` (protocol)
- `Lease.Verdict` (enum)

### Lease_Test_Support

- `Lease.Laws` (enum)

## Laws

- `Lease.Laws.violations(of:)`
