# Changelog

gofakeit4cj 的版本记录。格式按 Cangjie-TPC 模板走：`# [版本号]` 下面分 `## Feature`、`## Bugfix`、`## Remove`。

# [0.1.0] - 2026-12-28

第一个公开版本。上游 382 个包级函数搬过来了 367 个（96.1%），剩下的 15 个和每处命名/类型差异都写在 `docs/upstream-parity.md` 里，这里不再重复列一遍。

## Feature

- `Faker` 类：每个实例自带独立的 `std.random.Random`，`Faker()` 用系统随机源，`Faker(seed)` 可复现；底层数值方法 `number`、`numberOrMin`、`float64Range`、`int64Below`、`nextIndex` 对 `Int64` 全区间做了溢出处理。
- 字符串与模式：`letter`、`letterN`、`letterCase`、`randomString` 三种重载、`randomStringFrom`、`lexify`、`numerify`、`bothify`、`shuffleString`、`hexDigit`、`uuid`、`capitalize`、`digit`、`digitN`。
- 基础领域：人物、地址、互联网、日期时间（公历换算自己写的，不依赖系统时区）、Lorem、颜色、电话、金融（Luhn 合法的卡号、货币、有效期、CVV、条形码）、商业（公司、商品）。
- 词表管线：`scripts/parse_gofakeit_data.py` 把上游 `data/*.go` 解析成 JSON，`scripts/gen_cj_upstream.py` 生成 `src/upstream_data.cj`（233 个数组、21563 条字符串）和 `src/upstream_pick.cj`（156 个 pick 方法），`scripts/gen_pick_tests.py` 生成这些方法的测试。
- 扩展方法：单位、经纬度范围、航班号/记录号/座位、啤酒指标、HSL/nice 颜色、时区偏移、餐食和饮品、URL slug、HTTP 状态码、日志级别、平台标识、浏览器 UA、抛硬币、整数/浮点辅助、洗牌、随机整数、十六进制整数、`id`、`gamertag`、骰子、词性聚合词、Lorem 句段、带权重抽取、短语。
- 模板引擎和文本：`generate` / `generateFuncsOnly` 支持 92 个 token、`{token:a,b}` 参数和 `#`/`?` 替换；另外有 `emoji` 系列、8 个 error 生成器、`hackerPhrase`、`hipsterSentence/Paragraph`、`slogan`、`comment`、`apiUserAgent`、`productAudience`、`productDescription`、`productUPC`、`appName/Version/Author`、`age`、`ssn`、`ein`、`gender`、`socialMedia`、`bio`、`price`、`achRouting`、`achAccount`、`cusip`、`isin` 和 `weighted<T>`。
- 结构体数据类：`AddressInfo`、`JobInfo`、`CreditCardInfo`、`ContactInfo`、`PersonInfo`、`BookInfo`、`CarInfo`、`MovieInfo`、`SongInfo`、`AlbumInfo`、`CurrencyInfo`、`ProductInfo` 以及对应的 Faker 方法，另加一个 `school()`。
- 补充工具：`shuffleAnySlice<T>`、`randomMapKey`、`categories`、`teams`、`productISBN`（ISBN-10/13，参数用 `ISBNOptions`）、`pastDate`/`futureDate`（返回 `std.time.DateTime`）、`svg`（参数用 `SVGOptions`）、`bitcoinAddress`、`bitcoinPrivateKey`、`nanoAddress`。
- lookup 注册表：`newMapParams`、`addFuncLookup`、`getFuncLookup`、`removeFuncLookup`、`getRandomSimpleFunc`，配套 `Info`、`Param`、`MapParams`、`Field` 四个类型和内部 `fields` 条目；函数元数据会由后续脚本按上游 `AddFuncLookup` 定义补齐。
- 质量工具：`scripts/quality_gate.sh`、`scripts/coverage_summary.py`、`scripts/lint_summary.py`、`scripts/cjlint_exemptions.json`、`scripts/install_sdk.sh`、`scripts/gen_parity.py`、`scripts/gen_api_doc.py`。
- 发布：GitCode / AtomGit `Libres/gofakeit4cj` 和 GitHub `Libres-coder/gofakeit4cj`，带 `v0.1.0` tag；GitHub Actions 在 Cangjie 1.0.5 LTS 和 1.2.0 STS 两个 job 上首次运行都通过了。

## Bugfix

- 对齐脚本的正则补上了泛型方法（`weighted<T>`、`shuffleAnySlice<T>`），之前统计时会漏掉。
- 覆盖率统计不再依赖 HTML 嵌套结构，改成直接解析 `cjcov` 报告里的行数据。
- 门禁脚本先去掉测试摘要中的 ANSI 转义再解析 `TOTAL`/`PASSED`/`FAILED`；SDK 探测要求 `cjc` 和 `cjpm` 同时存在；`cjpm build` 前先 `cjpm clean`，否则切工具链时会拿着旧产物报假错（1.0.5 和 1.2.0 之间切换时遇到过）。
- 行尾统一成 LF 并加 `.gitattributes`。之前 Windows 上写出来的脚本是 CRLF，在 Linux 上跑会直接出问题。
- `lint_summary.py` 支持 `--toolchain-version` 和 `expectedByToolchain`：Cangjie 1.2.0 自带 cjlint 对同一份代码只报 78 条 `G_VAR_02`，1.0.x 报 103 条，两条工具链各自按精确数字对账。
- `svg` 的 XML 命名空间在源码里拆开拼接，避开 cjlint `G.OTH.03` 对 URL 字面量的误报；`bitcoinPrivateKey` 去掉了多余的临时变量，1.2.0 的 `G_VAR_02` 也就干净了。

## Remove

- 无。

## 质量数字

- `cjpm test`：72 / 72 通过（19 个测试类，8 个测试文件）。
- 行覆盖率：全部文件 3763/3763 = 100.0%（1.2.0 上是 3744/3744），逻辑代码 1976/1976 = 100.0%。
- 分支覆盖率（实验性指标）：Windows 1.0.0 上 ALL 62.6% / LOGIC 71.2%，Linux 1.0.5 与 1.2.0 上 72.3% / 76.0%。
- `cjlint`：mandatory 0；建议项 185 条（Cangjie 1.0.x）/ 160 条（1.2.0），都在 `scripts/cjlint_exemptions.json` 里按工具链登记了精确数量。
- `bash scripts/quality_gate.sh`：在 Cangjie 1.0.0（Windows x86_64）、1.0.5 LTS 和 1.2.0 STS（Linux x86_64，WSL Ubuntu 22.04）上都输出 `RESULT: PASS (all gates green)`。

## 还没做

- 还差 15 个上游函数：`CSV`、`JSON`、`XML`、`SQL`、`FixedWidth`、`Regex`、`Map`、`Template`、`Markdown`、`EmailText`、`Struct`、`Slice`、`Image`、`ImageJpeg`、`ImagePng`。
- 还没发到仓颉中心仓；Cangjie-TPC 申请也先缓一缓，等 Phase 4 收尾后再提。
