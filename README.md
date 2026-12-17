# PELICAN SCHEDULE

Native iOS timetable app and home-screen widget for subgroup 2.

## Structure

- `PelicanSchedule/` — SwiftUI app and timetable data.
- `PelicanScheduleWidget/` — WidgetKit extension.
- `project.yml` — XcodeGen project definition.
- `.github/workflows/ios-build.yml` — unsigned simulator build check.

## Build

Install XcodeGen, then run:

```sh
xcodegen generate
xcodebuild -project PELICAN-SCHEDULE.xcodeproj -scheme PelicanSchedule -sdk iphonesimulator -configuration Debug CODE_SIGNING_ALLOWED=NO build
```

A signed, device-installable IPA requires Apple code signing. The CI workflow only checks compilation.

## Timetable

Schedule entries are based on screenshots supplied by the user for subgroup 2. Verify entries against the university's live timetable before relying on them. Week parity currently uses 14 December 2026 as the denominator-week anchor.
