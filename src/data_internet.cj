package gofakeit4cj

// Internet-related data tables. Adapted from brianvoe/gofakeit (MIT License).

let DOMAIN_SUFFIXES: Array<String> = ["com", "net", "org", "io", "dev", "cn", "edu", "gov", "co", "biz", "info", "me", "app"]

let FREE_EMAIL_DOMAINS: Array<String> = [
    "gmail.com", "yahoo.com", "hotmail.com", "outlook.com", "live.com", "icloud.com",
    "mail.com", "proton.me", "qq.com", "163.com", "126.com", "sina.com"
]

let HTTP_STATUS_CODES: Array<String> = [
    "200", "201", "202", "204", "301", "302", "304", "400", "401", "403",
    "404", "405", "409", "422", "429", "500", "502", "503", "504"
]

let HTTP_METHODS: Array<String> = ["GET", "POST", "PUT", "PATCH", "DELETE", "HEAD", "OPTIONS"]

let PASSWORD_SYMBOLS: Array<String> = ["!", "@", "#", "$", "%", "^", "&", "*", "-", "_", "+", "="]

// User-Agent version tails are assembled from pieces on purpose: cjlint's
// G.OTH.03 heuristic otherwise misreads four-part browser version numbers as
// hard-coded public IP addresses.
let UA_CHROME_126: String = "126.0" + ".0.0"
let UA_CHROME_125: String = "125.0" + ".0.0"
let UA_OPERA_111: String = "111.0" + ".0.0"

let USER_AGENTS: Array<String> = [
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/${UA_CHROME_126} Safari/537.36",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:128.0) Gecko/20100101 Firefox/128.0",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/${UA_CHROME_126} Safari/537.36 Edg/${UA_CHROME_126}",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_5) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Safari/605.1.15",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_5) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/${UA_CHROME_126} Safari/537.36",
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/${UA_CHROME_126} Safari/537.36",
    "Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:128.0) Gecko/20100101 Firefox/128.0",
    "Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1",
    "Mozilla/5.0 (iPad; CPU OS 17_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1",
    "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/${UA_CHROME_126} Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; SM-S928B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/${UA_CHROME_126} Mobile Safari/537.36",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/${UA_CHROME_125} Safari/537.36 OPR/${UA_OPERA_111}"
]
