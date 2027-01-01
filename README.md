# sweep

The record of a sweep over a fleet of packages: what was built, tested and measured of each repository.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/sweep", branch: "main")`
- `.product(name: "Sweep", package: "sweep")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

Module `XML` here has the same name as the one of apple/swift-mmio, and no alias is known to build both into one app.

## Products

- `Sweep` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Sweep

- `Sweep` (enum)
- `Sweep.Allocations` (struct)
- `Sweep.Allocations.Count` (struct)
- `Sweep.Allocations.Growth` (struct)
- `Sweep.Allocations.Line` (enum)
- `Sweep.Allocations.Uncounted` (struct)
- `Sweep.Allocations.Uncounted.Digest` (struct)
- `Sweep.Allocations.Unmeasured` (struct)
- `Sweep.Attempt` (struct)
- `Sweep.Attempt.Kind` (enum)
- `Sweep.Check` (struct)
- `Sweep.Check.Owed` (enum)
- `Sweep.Comparison` (struct)
- `Sweep.Comparison.Dependent` (struct)
- `Sweep.Comparison.Measured` (struct)
- `Sweep.Comparison.Outcome` (enum)
- `Sweep.Header` (struct)
- `Sweep.Hidden` (struct)
- `Sweep.Hidden.Counts` (struct)
- `Sweep.Hidden.Entry` (struct)
- `Sweep.Hops` (struct)
- `Sweep.Hops.Counts` (struct)
- `Sweep.Job` (struct)
- `Sweep.Lint` (enum)
- `Sweep.Lint.Count` (struct)
- `Sweep.Lint.Left` (struct)
- `Sweep.Lint.Reading` (struct)
- `Sweep.Lint.Site` (struct)
- `Sweep.Lint.Summary` (struct)
- `Sweep.List` (struct)
- `Sweep.List.Entry` (struct)
- `Sweep.List.Error` (enum)
- `Sweep.List.Role` (enum)
- `Sweep.Loosening` (struct)
- `Sweep.Manifests` (struct)
- `Sweep.Measurement` (struct)
- `Sweep.Measures` (struct)
- `Sweep.Measures.Measure` (struct)
- `Sweep.Node` (struct)
- `Sweep.Part` (struct)
- `Sweep.Readme` (struct)
- `Sweep.Readme.Findings` (struct)
- `Sweep.Record` (struct)
- `Sweep.Record.Failure` (enum)
- `Sweep.Record.Line` (enum)
- `Sweep.Record.Section` (enum)
- `Sweep.Release` (struct)
- `Sweep.Release.Error` (enum)
- `Sweep.Release.Versions` (enum)
- `Sweep.Result` (struct)
- `Sweep.Result.Origin` (struct)
- `Sweep.Settings` (struct)
- `Sweep.Settings.Standing` (struct)
- `Sweep.State` (enum)
- `Sweep.Subject` (struct)
- `Sweep.Timing` (struct)
- `Sweep.Toolchain` (struct)
- `Sweep.Unpassed` (struct)
- `Sweep.Unpassed.Outcome` (enum)
