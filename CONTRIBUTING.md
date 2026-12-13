# Contributing

## Workflow

1. Open an issue first for anything larger than a small fix.
2. Branch from `master`. Name the branch for the work: `feat/`, `fix/`,
   `docs/`, `ci/` or `chore/`, for example `fix/adhan-snooze`.
3. Keep commits small and use
   [Conventional Commits](https://www.conventionalcommits.org):
   `fix: stop the adhan when the screen closes`.
4. Run the checks below, then open a pull request against `master`.
5. Merge once CI passes.

## Checks

```sh
dart format lib test
flutter analyze
flutter test
```

## Rules for changes

- Add a test for new logic, and for every bug you fix.
- A database table change needs a higher `schemaVersion`, an `onUpgrade` step
  and a passing `test/core/database/migration_test.dart`.
- Commit generated files (`*.g.dart`, `injection.config.dart`) with the source
  that produced them.
- Never commit Firebase configuration, keystores, `key.properties` or other
  secrets.
- Screen changes should work in light and dark mode. Include a screenshot in the
  pull request.
