# Changelog

All notable changes to gofakeit4cj are documented in this file.
Format follows the Cangjie-TPC template: `# [version]` with `## Feature` / `## Bugfix` / `## Remove`.

## [0.1.0] - 2026-12-28

First public incubation release: a partial port of gofakeit aligned with **358 / 382**
upstream package-level functions (93.7%). See `docs/upstream-parity.md` for the
per-function matrix and known semantic differences.

## Feature

- `Faker` class with an isolated, seedable `std.random.Random` source (`Faker()`,
  `Faker(seed: UInt64)`), plus overflow-safe numeric primitives (`number`, `numberOrMin`,
  `float64Range`, `int64Below`, `nextIndex`).
- String and pattern helpers: `letter`, `letterN`, `letterCase`, `randomString` overloads,
  `randomStringFrom`, `lexify`, `numerify`, `bothify`, `shuffleString`, `hexDigit`, `uuid`
  (v4), `capitalize`, `digit`, `digitN`.
- Base domains: person, address, internet, datetime (self-contained civil-calendar
  conversion without platform timezone dependency), lorem, color, phone, finance (Luhn-valid
  credit card numbers, currencies, expiry, CVV, barcode), business (company, product).
- Full upstream word-list data pipeline: `scripts/parse_gofakeit_data.py` parses
  `data/*.go`, `scripts/gen_cj_upstream.py` generates `src/upstream_data.cj`
  (233 arrays, 21563 entries, including the category index tables) and
  `src/upstream_pick.cj` (156 pick-based methods), and
  `scripts/gen_pick_tests.py` generates coverage tests for all generated methods.
- Batch 2 extensions (`src/upstream_more.cj`): units, latitude/longitude ranges, airline
  flight/record/seat numbers, beer metrics, HSL/nice colors, timezone offsets, meal and
  drink names, URL slugs, HTTP status codes, log levels, platform tokens, browser user
  agents, coin flip, signed/unsigned integer and float helpers, `shuffleInts`,
  `shuffleStrings`, `randomInt`, `randomUint`, `hexUint`, `id`, `gamertag`, `dice`,
  part-of-speech words, lorem sentences/paragraphs, weighted picking, phrases.
- Template engine and batch 3 (`src/upstream_template.cj`): `generate` and
  `generateFuncsOnly` supporting `{token}`, `{token:a,b}` and `#`/`?` replacement across
  92 tokens; `emoji`, `emojiSentence`, 8 error generators, `hackerPhrase`,
  `hipsterSentence`, `hipsterParagraph`, `slogan`, `comment`, `apiUserAgent`,
  `productAudience`, `productDescription`, `productUPC`, `appName`, `appVersion`,
  `appAuthor`, `age`, `ssn`, `ein`, `gender`, `socialMedia`, `bio`, `price`, `achRouting`,
  `achAccount`, `cusip`, `isin`, `weighted<T>`.
- Batch 5 extensions (`src/upstream_extra.cj`, `src/isbn_options.cj`): generic
  `shuffleAnySlice<T>(values)`, deterministic `randomMapKey<K, V>(map)` over `HashMap`,
  `categories()` (34 upstream categories with sorted sub-keys), `teams(people, teamNames)`
  even distribution without mutating input, and `productISBN(options!: ?ISBNOptions = None)`
  generating checksum-valid ISBN-13 (prefix 978) and ISBN-10 (including check digit X),
  plus `pastDate()` / `futureDate()` returning `std.time.DateTime` 1-12 hours before/after
  the current local time (mirroring upstream `PastDate` / `FutureDate`).
- Structured data classes (`src/upstream_structs.cj`): `AddressInfo`, `JobInfo`,
  `CreditCardInfo`, `ContactInfo`, `PersonInfo`, `BookInfo`, `CarInfo`, `MovieInfo`,
  `SongInfo`, `AlbumInfo`, `CurrencyInfo`, `ProductInfo` and corresponding `Faker`
  factory methods, plus `school()`.
- Quality tooling: `scripts/quality_gate.sh` (build, tests, coverage gate >= 90%,
  cjlint with exact-count suggestion exemption reconciliation), `scripts/coverage_summary.py`,
  `scripts/lint_summary.py`, `scripts/cjlint_exemptions.json`, `scripts/gen_parity.py`,
  `scripts/gen_api_doc.py`, `scripts/install_sdk.sh`.
- Documentation: `README.md` (TPC-style sections and badges), `docs/design.md`,
  `docs/quality-gate.md`, `docs/coverage-report.md`, `docs/api.md`,
  `docs/upstream-parity.md`, `NOTICE`, `README.OpenSource.md` (JSON attribution format),
  and `examples/demo`.
- CI workflow `.github/workflows/ci.yml` for Linux with Cangjie 1.0.5 (LTS) and 1.2.0
  (STS), running the same quality gate as local development; the first public run
  passed both matrix jobs (GitHub Actions run 52187487215).
- Public repositories: GitCode/AtomGit `Libres/gofakeit4cj` and GitHub
  `Libres-coder/gofakeit4cj`, with annotated tag `v0.1.0`.
- Verified end-to-end on three toolchains: Cangjie 1.0.0 (Windows x86_64), Cangjie 1.0.5
  LTS and 1.2.0 STS (Linux x86_64, WSL Ubuntu 22.04) — build PASS, tests 67/67, line
  coverage 100%, cjlint mandatory 0. The seeded `examples/demo` output (26 lines) is
  byte-identical between Windows 1.0.0 and Linux 1.2.0.

## Bugfix

- Fixed the parity scanner so generic public methods (`public func weighted<T>(...)`)
  are counted; the alignment matrix now matches the actual source tree.
- Coverage summary parser replaced the HTML tree parser with a regex-based parser that
  is robust against nested HTML tables and reports exact per-file line and branch counts.
- Quality gate script: ANSI-colored test summaries are stripped before parsing
  `TOTAL`/`PASSED`/`FAILED`; SDK auto-detection requires both `cjc` and `cjpm`;
  `cjpm clean` runs before build so artifacts from different Cangjie versions never mix.
- Normalized mixed CRLF/LF line endings and added `.gitattributes` (`* text=auto eol=lf`)
  so shell scripts execute cleanly on Linux runners; generator scripts always write LF.
- `scripts/lint_summary.py` accepts `--toolchain-version` and supports per-toolchain
  exact counts (`expectedByToolchain`): cjlint shipped with Cangjie 1.2.0 reports 77
  `G_VAR_02_min_scope` findings for the same source tree where 1.0.x reports 102; all
  other rule counts are identical across the three toolchains.

## Remove

- Nothing removed in this release.

## Quality

- `cjpm build`: PASS.
- `cjpm test`: 67 / 67 passed, 0 failed, 0 error (18 test classes in 7 test files).
- Coverage (`cjpm test --coverage` + `cjcov`): ALL lines 3453/3453 = 100.0% (3453 on
  Windows 1.0.0 and Linux 1.0.5, 3435/3435 on 1.2.0); LOGIC lines 1835/1835 = 100.0%
  (gate threshold >= 90%); experimental branch coverage 62.2% ALL / 71.0% LOGIC on
  Windows 1.0.0 and 71.8% ALL / 75.5% LOGIC on Linux 1.0.5/1.2.0.
- `cjlint`: 0 mandatory findings; 172 suggestion findings on Cangjie 1.0.x (102
  `G_VAR_02_min_scope`) and 147 on Cangjie 1.2.0 (77 `G_VAR_02_min_scope`), all reconciled
  against `scripts/cjlint_exemptions.json` with exact toolchain-aware counts.
- `bash scripts/quality_gate.sh`: `RESULT: PASS (all gates green)` on Cangjie 1.0.0
  (Windows x86_64), Cangjie 1.0.5 LTS and Cangjie 1.2.0 STS (Linux x86_64, WSL).

## Known limitations

- Partial port: 24 upstream functions remain unimplemented — format/document generators
  (`CSV`, `JSON`, `XML`, `SQL`, `FixedWidth`, `Regex`, `Map`, `Template`, `Markdown`,
  `EmailText`), reflection-based `Struct`/`Slice`, lookup registry (`NewMapParams`,
  `GetRandomSimpleFunc`, `AddFuncLookup`, `GetFuncLookup`, `RemoveFuncLookup`), image/SVG
  (`Image`, `ImageJpeg`, `ImagePng`, `Svg`), and cryptocurrency addresses
  (`BitcoinAddress`, `BitcoinPrivateKey`, `NanoAddress`).
- Not yet published to the Cangjie central package repository (`pkg.cangjie-lang.cn`).
- Hosted GitHub Actions CI passed on its first run for both Cangjie 1.0.5 (LTS) and
  1.2.0 (STS), matching the local Linux WSL verification.
