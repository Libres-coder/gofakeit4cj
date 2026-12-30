package gofakeit4cj

import std.collection.ArrayList
import std.collection.HashMap
import std.convert.Parsable

// Parser for the Go text/template subset supported by Faker.template.
// Supports actions {{...}}, comments, whitespace trimming, variables,
// if/else/end, range/else/end, with/else/end, define/template/block,
// pipelines, literals, field access, and parenthesized sub-pipelines.

let TEMPLATE_ROOT_NAME: String = "CodeRun"
let TK_IDENT: Int64 = 0
let TK_DOT: Int64 = 1
let TK_VAR: Int64 = 2
let TK_STRING: Int64 = 3
let TK_INT: Int64 = 4
let TK_FLOAT: Int64 = 5
let TK_LPAREN: Int64 = 6
let TK_RPAREN: Int64 = 7
let TK_PIPE: Int64 = 8
let TK_DECLARE: Int64 = 9
let TK_ASSIGN: Int64 = 10
let TK_COMMA: Int64 = 11

class TemplateToken {
    let kind: Int64
    let text: String

    init(kind!: Int64, text!: String) {
        this.kind = kind
        this.text = text
    }
}

sealed interface TemplateChunk {}

class TemplateUnknownChunk <: TemplateChunk {}

class TemplateTextChunk <: TemplateChunk {
    var text: String

    init(text!: String) {
        this.text = text
    }
}

class TemplateActionChunk <: TemplateChunk {
    let tokens: Array<TemplateToken>

    init(tokens!: Array<TemplateToken>) {
        this.tokens = tokens
    }
}

sealed interface TemplateStmt {}

class TemplateTextStmt <: TemplateStmt {
    let text: String

    init(text!: String) {
        this.text = text
    }
}

class TemplateOutputStmt <: TemplateStmt {
    let pipeline: TemplatePipeline

    init(pipeline!: TemplatePipeline) {
        this.pipeline = pipeline
    }
}

class TemplateNoopStmt <: TemplateStmt {
    init() {}
}

class TemplateBreakStmt <: TemplateStmt {
    init() {}
}

class TemplateContinueStmt <: TemplateStmt {
    init() {}
}

class TemplateInvokeStmt <: TemplateStmt {
    let name: String
    let pipeline: ?TemplatePipeline

    init(name!: String, pipeline!: ?TemplatePipeline) {
        this.name = name
        this.pipeline = pipeline
    }
}

class TemplateSet {
    let root: ArrayList<TemplateStmt>
    let definitions: HashMap<String, ArrayList<TemplateStmt>>

    init(root!: ArrayList<TemplateStmt>, definitions!: HashMap<String, ArrayList<TemplateStmt>>) {
        this.root = root
        this.definitions = definitions
    }
}

class TemplateAssignStmt <: TemplateStmt {
    let name: String
    let declare: Bool
    let pipeline: TemplatePipeline

    init(name!: String, declare!: Bool, pipeline!: TemplatePipeline) {
        this.name = name
        this.declare = declare
        this.pipeline = pipeline
    }
}

class TemplateIfStmt <: TemplateStmt {
    let varName: String
    let varDeclare: Bool
    let cond: TemplatePipeline
    let thenBody: ArrayList<TemplateStmt>
    let elseBody: ArrayList<TemplateStmt>

    init(varName!: String, varDeclare!: Bool, cond!: TemplatePipeline, thenBody!: ArrayList<TemplateStmt>, elseBody!: ArrayList<TemplateStmt>) {
        this.varName = varName
        this.varDeclare = varDeclare
        this.cond = cond
        this.thenBody = thenBody
        this.elseBody = elseBody
    }
}

class TemplateWithStmt <: TemplateStmt {
    let varName: String
    let varDeclare: Bool
    let pipeline: TemplatePipeline
    let body: ArrayList<TemplateStmt>
    let elseBody: ArrayList<TemplateStmt>

    init(varName!: String, varDeclare!: Bool, pipeline!: TemplatePipeline, body!: ArrayList<TemplateStmt>, elseBody!: ArrayList<TemplateStmt>) {
        this.varName = varName
        this.varDeclare = varDeclare
        this.pipeline = pipeline
        this.body = body
        this.elseBody = elseBody
    }
}

class TemplateRangeStmt <: TemplateStmt {
    let indexVar: String
    let valueVar: String
    let varDeclare: Bool
    let pipeline: TemplatePipeline
    let body: ArrayList<TemplateStmt>
    let elseBody: ArrayList<TemplateStmt>

    init(indexVar!: String, valueVar!: String, varDeclare!: Bool, pipeline!: TemplatePipeline, body!: ArrayList<TemplateStmt>, elseBody!: ArrayList<TemplateStmt>) {
        this.indexVar = indexVar
        this.valueVar = valueVar
        this.varDeclare = varDeclare
        this.pipeline = pipeline
        this.body = body
        this.elseBody = elseBody
    }
}

sealed interface TemplateExpr {}

class TemplateLiteralExpr <: TemplateExpr {
    let value: Any

    init(value!: Any) {
        this.value = value
    }
}

class TemplateDotExpr <: TemplateExpr {
    init() {}
}

class TemplateFieldExpr <: TemplateExpr {
    let fields: Array<String>

    init(fields!: Array<String>) {
        this.fields = fields
    }
}

class TemplateVarExpr <: TemplateExpr {
    let name: String
    let fields: Array<String>

    init(name!: String, fields!: Array<String>) {
        this.name = name
        this.fields = fields
    }
}

class TemplateParenExpr <: TemplateExpr {
    let pipeline: TemplatePipeline

    init(pipeline!: TemplatePipeline) {
        this.pipeline = pipeline
    }
}

class TemplateCallExpr <: TemplateExpr {
    let name: String
    let args: Array<TemplateExpr>

    init(name!: String, args!: Array<TemplateExpr>) {
        this.name = name
        this.args = args
    }
}

class TemplateCommand {
    let funcName: ?String
    let single: ?TemplateExpr
    let args: Array<TemplateExpr>

    init(funcName!: ?String = None, single!: ?TemplateExpr = None, args!: Array<TemplateExpr> = Array<TemplateExpr>()) {
        this.funcName = funcName
        this.single = single
        this.args = args
    }
}

class TemplatePipeline {
    let commands: Array<TemplateCommand>

    init(commands!: Array<TemplateCommand>) {
        this.commands = commands
    }
}

func templateIsWhitespace(c: Rune): Bool {
    return c == r' ' || c == r'\t' || c == r'\n' || c == r'\r'
}

func templateIsIdentStart(c: Rune): Bool {
    return (c >= r'a' && c <= r'z') || (c >= r'A' && c <= r'Z') || c == r'_'
}

func templateIsIdentPart(c: Rune): Bool {
    return templateIsIdentStart(c) || (c >= r'0' && c <= r'9')
}

func templateIsDigit(c: Rune): Bool {
    return c >= r'0' && c <= r'9'
}

func templateTrimSpaces(text: String): String {
    let runes = text.toRuneArray()
    var start = 0
    var end = runes.size
    while (start < end && templateIsWhitespace(runes[start])) {
        start++
    }
    while (end > start && templateIsWhitespace(runes[end - 1])) {
        end--
    }
    return templateRunesText(runes, start, end)
}

func templateTrimRightWhitespace(text: String): String {
    let runes = text.toRuneArray()
    var end = runes.size
    while (end > 0 && templateIsWhitespace(runes[end - 1])) {
        end--
    }
    return templateRunesText(runes, 0, end)
}

func templateTrimLeftWhitespace(text: String): String {
    let runes = text.toRuneArray()
    var start = 0
    while (start < runes.size && templateIsWhitespace(runes[start])) {
        start++
    }
    return templateRunesText(runes, start, runes.size)
}

func templateStrInArray(text: String, values: Array<String>): Bool {
    for (value in values) {
        if (value == text) {
            return true
        }
    }
    return false
}

func templateHexValue(c: Rune): Int64 {
    if (c >= r'0' && c <= r'9') {
        return Int64(UInt32(c) - UInt32(r'0'))
    }
    if (c >= r'a' && c <= r'f') {
        return Int64(UInt32(c) - UInt32(r'a')) + 10
    }
    if (c >= r'A' && c <= r'F') {
        return Int64(UInt32(c) - UInt32(r'A')) + 10
    }
    return -1
}

/// Scans a double-quoted Go string literal starting at [start].
///
/// @throws IllegalArgumentException when a string escape or closing quote is invalid
func templateScanQuotedString(runes: Array<Rune>, start: Int64): (String, Int64) {
    let sb = StringBuilder()
    var i = start + 1
    while (i < runes.size) {
        let c = runes[i]
        if (c == r'"') {
            return (sb.toString(), i + 1)
        }
        if (c != r'\\') {
            sb.append(c)
            i++
            continue
        }
        i++
        if (i >= runes.size) {
            throw IllegalArgumentException("template: unterminated quoted string")
        }
        let esc = runes[i]
        i++
        if (esc == r'n') {
            sb.append("\n")
        } else if (esc == r't') {
            sb.append("\t")
        } else if (esc == r'r') {
            sb.append("\r")
        } else if (esc == r'a') {
            sb.append(Rune(UInt32(7)))
        } else if (esc == r'b') {
            sb.append(Rune(UInt32(8)))
        } else if (esc == r'f') {
            sb.append(Rune(UInt32(12)))
        } else if (esc == r'v') {
            sb.append(Rune(UInt32(11)))
        } else if (esc == r'\\' || esc == r'"' || esc == r'\'') {
            sb.append(esc)
        } else if (esc == r'x' || esc == r'u' || esc == r'U') {
            var digits = 2
            if (esc == r'u') {
                digits = 4
            } else if (esc == r'U') {
                digits = 8
            }
            var code = 0
            for (_ in 0..digits) {
                if (i >= runes.size) {
                    throw IllegalArgumentException("template: invalid string escape")
                }
                let value = templateHexValue(runes[i])
                if (value < 0) {
                    throw IllegalArgumentException("template: invalid string escape")
                }
                code = code * 16 + value
                i++
            }
            sb.append(Rune(UInt32(code)))
        } else if (esc >= r'0' && esc <= r'7') {
            var code = Int64(UInt32(esc) - UInt32(r'0'))
            var count = 1
            while (count < 3 && i < runes.size && runes[i] >= r'0' && runes[i] <= r'7') {
                code = code * 8 + Int64(UInt32(runes[i]) - UInt32(r'0'))
                i++
                count++
            }
            sb.append(Rune(UInt32(code)))
        } else {
            throw IllegalArgumentException("template: invalid string escape")
        }
    }
    throw IllegalArgumentException("template: unterminated quoted string")
}

/// Scans a number token starting at [start] and returns its text and next index.
///
/// @throws IllegalArgumentException when the number is malformed
func templateScanNumber(runes: Array<Rune>, start: Int64): (String, Int64, Bool) {
    var i = start
    if (runes[i] == r'-') {
        i++
    }
    if (i + 1 < runes.size && runes[i] == r'0' && (runes[i + 1] == r'x' || runes[i + 1] == r'X')) {
        let begin = start
        i += 2
        var value = 0
        var digits = 0
        while (i < runes.size) {
            let digit = templateHexValue(runes[i])
            if (digit < 0) {
                break
            }
            value = value * 16 + digit
            digits++
            i++
        }
        if (digits == 0) {
            throw IllegalArgumentException("template: invalid number")
        }
        var result = value
        let text = templateRunesText(runes, begin, i)
        if (text.startsWith("-")) {
            result = -value
        }
        return (result.toString(), i, false)
    }
    let begin = start
    while (i < runes.size && templateIsDigit(runes[i])) {
        i++
    }
    if (i == start || (i == start + 1 && runes[start] == r'-')) {
        throw IllegalArgumentException("template: invalid number")
    }
    var isFloat = false
    if (i + 1 < runes.size && runes[i] == r'.' && templateIsDigit(runes[i + 1])) {
        isFloat = true
        i++
        while (i < runes.size && templateIsDigit(runes[i])) {
            i++
        }
    }
    if (i < runes.size && (runes[i] == r'e' || runes[i] == r'E')) {
        isFloat = true
        i++
        if (i < runes.size && (runes[i] == r'+' || runes[i] == r'-')) {
            i++
        }
        let expStart = i
        while (i < runes.size && templateIsDigit(runes[i])) {
            i++
        }
        if (i == expStart) {
            throw IllegalArgumentException("template: invalid number")
        }
    }
    if (i < runes.size) {
        if (templateIsIdentPart(runes[i])) {
            throw IllegalArgumentException("template: invalid number")
        }
    }
    return (templateRunesText(runes, begin, i), i, isFloat)
}

/// Tokenizes the inside of one action.
///
/// @throws IllegalArgumentException when the action contains an unexpected character, string or number
func templateTokenize(content: String): Array<TemplateToken> {
    let runes = content.toRuneArray()
    let tokens = ArrayList<TemplateToken>()
    var i = 0
    while (i < runes.size) {
        let c = runes[i]
        if (templateIsWhitespace(c)) {
            i++
        } else if (c == r'"') {
            let (text, next) = templateScanQuotedString(runes, i)
            tokens.add(TemplateToken(kind: TK_STRING, text: text))
            i = next
        } else if (c == r'`') {
            var j = i + 1
            while (j < runes.size && runes[j] != r'`') {
                j++
            }
            if (j >= runes.size) {
                throw IllegalArgumentException("template: unterminated raw string")
            }
            tokens.add(TemplateToken(kind: TK_STRING, text: templateRunesText(runes, i + 1, j)))
            i = j + 1
        } else if (c == r':') {
            if (i + 1 < runes.size && runes[i + 1] == r'=') {
                tokens.add(TemplateToken(kind: TK_DECLARE, text: ":="))
                i += 2
            } else {
                throw IllegalArgumentException("template: unexpected character ':'")
            }
        } else if (c == r'=') {
            tokens.add(TemplateToken(kind: TK_ASSIGN, text: "="))
            i++
        } else if (c == r'|') {
            tokens.add(TemplateToken(kind: TK_PIPE, text: "|"))
            i++
        } else if (c == r'(') {
            tokens.add(TemplateToken(kind: TK_LPAREN, text: "("))
            i++
        } else if (c == r')') {
            tokens.add(TemplateToken(kind: TK_RPAREN, text: ")"))
            i++
        } else if (c == r',') {
            tokens.add(TemplateToken(kind: TK_COMMA, text: ","))
            i++
        } else if (c == r'.') {
            tokens.add(TemplateToken(kind: TK_DOT, text: "."))
            i++
        } else if (c == r'$') {
            var j = i + 1
            while (j < runes.size) {
                if (!templateIsIdentPart(runes[j])) {
                    break
                }
                j++
            }
            tokens.add(TemplateToken(kind: TK_VAR, text: templateRunesText(runes, i, j)))
            i = j
        } else if (templateIsDigit(c) || (c == r'-' && i + 1 < runes.size && templateIsDigit(runes[i + 1]))) {
            let (text, next, isFloat) = templateScanNumber(runes, i)
            if (isFloat) {
                tokens.add(TemplateToken(kind: TK_FLOAT, text: text))
            } else {
                tokens.add(TemplateToken(kind: TK_INT, text: text))
            }
            i = next
        } else if (templateIsIdentStart(c)) {
            var j = i + 1
            while (j < runes.size) {
                if (!templateIsIdentPart(runes[j])) {
                    break
                }
                j++
            }
            tokens.add(TemplateToken(kind: TK_IDENT, text: templateRunesText(runes, i, j)))
            i = j
        } else {
            throw IllegalArgumentException("template: unexpected character '${c}'")
        }
    }
    return tokens.toArray()
}

func templateFindOpen(runes: Array<Rune>, from: Int64): Int64 {
    var i = from
    while (i + 1 < runes.size) {
        if (runes[i] == r'{' && runes[i + 1] == r'{') {
            return i
        }
        i++
    }
    return -1
}

/// Finds the end of an action starting before [start]; returns (contentEnd, nextIndex, trimRight).
///
/// @throws IllegalArgumentException when the action is not closed or contains an unterminated string
func templateFindActionEnd(runes: Array<Rune>, start: Int64): (Int64, Int64, Bool) {
    var i = start
    while (i < runes.size) {
        let c = runes[i]
        if (c == r'"') {
            let (_, next) = templateScanQuotedString(runes, i)
            i = next
        } else if (c == r'`') {
            var j = i + 1
            while (j < runes.size && runes[j] != r'`') {
                j++
            }
            if (j >= runes.size) {
                throw IllegalArgumentException("template: unterminated raw string")
            }
            i = j + 1
        } else if (c == r'/' && i + 1 < runes.size && runes[i + 1] == r'*') {
            var j = i + 2
            var closed = false
            while (j + 1 < runes.size) {
                if (runes[j] == r'*' && runes[j + 1] == r'/') {
                    closed = true
                    j += 2
                    break
                }
                j++
            }
            if (!closed) {
                throw IllegalArgumentException("template: unclosed comment")
            }
            i = j
        } else if (c == r'-' && i + 1 < runes.size && runes[i + 1] == r'}' && i + 2 < runes.size && runes[i + 2] == r'}' && i > start && templateIsWhitespace(runes[i - 1])) {
            return (i - 1, i + 3, true)
        } else if (c == r'}' && i + 1 < runes.size && runes[i + 1] == r'}') {
            return (i, i + 2, false)
        } else {
            i++
        }
    }
    throw IllegalArgumentException("template: unclosed action")
}

/// Splits template text into text chunks and tokenized action chunks.
///
/// @throws IllegalArgumentException when an action or string is malformed
func templateScanChunks(input: String): ArrayList<TemplateChunk> {
    let runes = input.toRuneArray()
    let chunks = ArrayList<TemplateChunk>()
    var pos = 0
    var trimNext = false
    while (pos < runes.size) {
        let open = templateFindOpen(runes, pos)
        if (open < 0) {
            var text = templateRunesText(runes, pos, runes.size)
            if (trimNext) {
                text = templateTrimLeftWhitespace(text)
            }
            if (text.size > 0) {
                chunks.add(TemplateTextChunk(text: text))
            }
            trimNext = false
            break
        }
        if (pos < open) {
            var text = templateRunesText(runes, pos, open)
            if (trimNext) {
                text = templateTrimLeftWhitespace(text)
            }
            trimNext = false
            if (text.size > 0) {
                chunks.add(TemplateTextChunk(text: text))
            }
        } else {
            trimNext = false
        }
        var contentStart = open + 2
        if (contentStart + 1 < runes.size && runes[contentStart] == r'-' && templateIsWhitespace(runes[contentStart + 1])) {
            contentStart++
            if (chunks.size > 0) {
                match (chunks[chunks.size - 1]) {
                    case previous: TemplateTextChunk => previous.text = templateTrimRightWhitespace(previous.text)
                    case _ => ()
                }
            }
        }
        let endInfo = templateFindActionEnd(runes, contentStart)
        let content = templateRunesText(runes, contentStart, endInfo[0])
        let trimmed = templateTrimSpaces(content)
        if (!(trimmed.startsWith("/*") && trimmed.endsWith("*/"))) {
            chunks.add(TemplateActionChunk(tokens: templateTokenize(content)))
        }
        pos = endInfo[1]
        trimNext = endInfo[2]
    }
    return chunks
}

func templateIsLiteralWord(text: String): Bool {
    return text == "true" || text == "false" || text == "nil"
}

func templateFindMatchingParen(tokens: Array<TemplateToken>, from: Int64, end: Int64): Int64 {
    var depth = 1
    var i = from
    while (i < end) {
        if (tokens[i].kind == TK_LPAREN) {
            depth++
        } else if (tokens[i].kind == TK_RPAREN) {
            depth--
            if (depth == 0) {
                return i
            }
        }
        i++
    }
    return -1
}

class TemplateExprParser {
    let tokens: Array<TemplateToken>
    var pos: Int64
    let end: Int64

    init(tokens: Array<TemplateToken>, start: Int64, end: Int64) {
        this.tokens = tokens
        this.pos = start
        this.end = end
    }

    /// Parses the whole token range as one pipeline.
    ///
    /// @throws IllegalArgumentException when the pipeline syntax is invalid
    func parsePipeline(): TemplatePipeline {
        let commands = ArrayList<TemplateCommand>()
        commands.add(parseCommand())
        while (pos < end && tokens[pos].kind == TK_PIPE) {
            pos++
            commands.add(parseCommand())
        }
        if (pos < end) {
            throw IllegalArgumentException("template: unexpected token \"${tokens[pos].text}\"")
        }
        return TemplatePipeline(commands: commands.toArray())
    }

    /// @throws IllegalArgumentException when the command syntax is invalid
    func parseCommand(): TemplateCommand {
        if (pos >= end) {
            throw IllegalArgumentException("template: missing value for command")
        }
        let first = tokens[pos]
        if (first.kind == TK_IDENT) {
            if (!templateIsLiteralWord(first.text)) {
                pos++
                let args = ArrayList<TemplateExpr>()
                while (pos < end && tokens[pos].kind != TK_PIPE && tokens[pos].kind != TK_RPAREN) {
                    args.add(parseOperand())
                }
                return TemplateCommand(funcName: Some(first.text), args: args.toArray())
            }
        }
        let expr = parseOperand()
        if (pos < end && tokens[pos].kind != TK_PIPE && tokens[pos].kind != TK_RPAREN) {
            throw IllegalArgumentException("template: can't give argument to non-function")
        }
        return TemplateCommand(single: Some(expr))
    }

    /// @throws IllegalArgumentException when an operand is malformed
    func parseOperand(): TemplateExpr {
        if (pos >= end) {
            throw IllegalArgumentException("template: missing operand")
        }
        let token = tokens[pos]
        if (token.kind == TK_STRING) {
            pos++
            return TemplateLiteralExpr(value: token.text)
        }
        if (token.kind == TK_INT) {
            pos++
            try {
                return TemplateLiteralExpr(value: Int64.parse(token.text))
            } catch (e: Exception) {
                throw IllegalArgumentException("template: invalid integer \"${token.text}\"")
            }
        }
        if (token.kind == TK_FLOAT) {
            pos++
            try {
                return TemplateLiteralExpr(value: Float64.parse(token.text))
            } catch (e: Exception) {
                throw IllegalArgumentException("template: invalid float \"${token.text}\"")
            }
        }
        if (token.kind == TK_IDENT) {
            pos++
            if (token.text == "true") {
                return TemplateLiteralExpr(value: true)
            }
            if (token.text == "false") {
                return TemplateLiteralExpr(value: false)
            }
            if (token.text == "nil") {
                return TemplateLiteralExpr(value: ())
            }
            return TemplateCallExpr(name: token.text, args: Array<TemplateExpr>())
        }
        if (token.kind == TK_DOT) {
            pos++
            let fields = parseFieldChain()
            if (fields.size == 0) {
                return TemplateDotExpr()
            }
            return TemplateFieldExpr(fields: fields)
        }
        if (token.kind == TK_VAR) {
            pos++
            let fields = parseFieldChain()
            return TemplateVarExpr(name: token.text, fields: fields)
        }
        if (token.kind == TK_LPAREN) {
            pos++
            let close = templateFindMatchingParen(tokens, pos, end)
            if (close < 0) {
                throw IllegalArgumentException("template: unclosed left paren")
            }
            let sub = TemplateExprParser(tokens, pos, close)
            let pipeline = sub.parsePipeline()
            pos = close + 1
            return TemplateParenExpr(pipeline: pipeline)
        }
        throw IllegalArgumentException("template: unexpected token \"${token.text}\"")
    }

    func parseFieldChain(): Array<String> {
        let fields = ArrayList<String>()
        if (pos < end && tokens[pos].kind == TK_DOT) {
            pos++
        }
        if (pos < end && tokens[pos].kind == TK_IDENT) {
            fields.add(tokens[pos].text)
            pos++
            while (pos + 1 < end && tokens[pos].kind == TK_DOT && tokens[pos + 1].kind == TK_IDENT) {
                fields.add(tokens[pos + 1].text)
                pos += 2
            }
        }
        return fields.toArray()
    }
}

/// @throws IllegalArgumentException when the pipeline is missing or malformed
func templateParsePipeline(tokens: Array<TemplateToken>, start: Int64): TemplatePipeline {
    if (start >= tokens.size) {
        throw IllegalArgumentException("template: missing pipeline")
    }
    let parser = TemplateExprParser(tokens, start, tokens.size)
    return parser.parsePipeline()
}

func templateIsStopToken(tokens: Array<TemplateToken>, stops: Array<String>): Bool {
    if (tokens[0].kind != TK_IDENT) {
        return false
    }
    return templateStrInArray(tokens[0].text, stops)
}

func templateTokenDisplay(tokens: Array<TemplateToken>, index: Int64): String {
    let display = tokens[index].text
    if (tokens[index].kind == TK_DOT && index + 1 < tokens.size && tokens[index + 1].kind == TK_IDENT) {
        return "." + tokens[index + 1].text
    }
    return display
}

class TemplateParser {
    let chunks: ArrayList<TemplateChunk>
    let definitions = HashMap<String, ArrayList<TemplateStmt>>()
    var pos: Int64 = 0
    var stopKeyword: String = ""
    var stopTokens: Array<TemplateToken> = Array<TemplateToken>()
    var rangeDepth: Int64 = 0

    init(chunks!: ArrayList<TemplateChunk>) {
        this.chunks = chunks
    }

    func parseAll(): TemplateSet {
        let root = parseBlock(Array<String>(), true)
        return TemplateSet(root: root, definitions: definitions)
    }

    /// Parses statements until one of [stops] actions or the end of input.
    ///
    /// @throws IllegalArgumentException when a block is not terminated or an action is malformed
    func parseBlock(stops: Array<String>, allowDefine: Bool): ArrayList<TemplateStmt> {
        let stmts = ArrayList<TemplateStmt>()
        while (pos < chunks.size) {
            match (chunks[pos]) {
                case textChunk: TemplateTextChunk =>
                    pos++
                    if (textChunk.text.size > 0) {
                        stmts.add(TemplateTextStmt(text: textChunk.text))
                    }
                case actionChunk: TemplateActionChunk =>
                    let tokens = actionChunk.tokens
                    if (tokens.size == 0) {
                        pos++
                        continue
                    }
                    if (templateIsStopToken(tokens, stops)) {
                        stopKeyword = tokens[0].text
                        stopTokens = tokens
                        pos++
                        return stmts
                    }
                    pos++
                    stmts.add(parseAction(tokens, allowDefine))
                case _ => throw IllegalArgumentException("template: unknown chunk")
            }
        }
        if (stops.size > 0) {
            throw IllegalArgumentException("template: unexpected EOF; missing end")
        }
        return stmts
    }

    /// @throws IllegalArgumentException when a define/block/template clause name is malformed
    func clauseName(tokens: Array<TemplateToken>, keyword: String): String {
        if (tokens.size < 2) {
            throw IllegalArgumentException("template: missing value for ${keyword} clause")
        }
        if (tokens[1].kind != TK_STRING) {
            throw IllegalArgumentException("template: unexpected \"${templateTokenDisplay(tokens, 1)}\" in ${keyword} clause")
        }
        return tokens[1].text
    }

    /// @throws IllegalArgumentException when break/continue has arguments or is outside a range
    func parseLoopControl(tokens: Array<TemplateToken>, keyword: String): TemplateStmt {
        if (tokens.size > 1) {
            throw IllegalArgumentException("template: unexpected \"${templateTokenDisplay(tokens, 1)}\" in {{${keyword}}}")
        }
        if (rangeDepth == 0) {
            throw IllegalArgumentException("template: {{${keyword}}} outside {{range}}")
        }
        if (keyword == "break") {
            return TemplateBreakStmt()
        }
        return TemplateContinueStmt()
    }

    /// @throws IllegalArgumentException when the name is already defined (including the root template)
    func registerDefinition(name: String, body: ArrayList<TemplateStmt>): Unit {
        if (name == TEMPLATE_ROOT_NAME || definitions.contains(name)) {
            throw IllegalArgumentException("template: multiple definition of template \"${name}\"")
        }
        definitions.add(name, body)
    }

    /// @throws IllegalArgumentException when define is nested or its body is malformed
    func parseDefine(tokens: Array<TemplateToken>, allowDefine: Bool): TemplateStmt {
        if (!allowDefine) {
            throw IllegalArgumentException("template: unexpected <define> in command")
        }
        let name = clauseName(tokens, "define")
        if (tokens.size > 2) {
            throw IllegalArgumentException("template: unexpected \"${tokens[2].text}\" in define clause")
        }
        let savedDepth = rangeDepth
        rangeDepth = 0
        let body = parseBlock(["end"], false)
        rangeDepth = savedDepth
        if (stopTokens.size != 1) {
            throw IllegalArgumentException("template: unexpected tokens after end")
        }
        registerDefinition(name, body)
        return TemplateNoopStmt()
    }

    /// @throws IllegalArgumentException when the block clause or body is malformed
    func parseBlockAction(tokens: Array<TemplateToken>): TemplateStmt {
        let name = clauseName(tokens, "block")
        if (tokens.size < 3) {
            throw IllegalArgumentException("template: missing value for block clause")
        }
        let pipeline = templateParsePipeline(tokens, 2)
        let savedDepth = rangeDepth
        rangeDepth = 0
        let body = parseBlock(["end"], false)
        rangeDepth = savedDepth
        if (stopTokens.size != 1) {
            throw IllegalArgumentException("template: unexpected tokens after end")
        }
        registerDefinition(name, body)
        return TemplateInvokeStmt(name: name, pipeline: Some(pipeline))
    }

    /// @throws IllegalArgumentException when the template clause is malformed
    func parseTemplateAction(tokens: Array<TemplateToken>): TemplateStmt {
        let name = clauseName(tokens, "template")
        if (tokens.size == 2) {
            return TemplateInvokeStmt(name: name, pipeline: None)
        }
        if (tokens[2].kind == TK_PIPE) {
            throw IllegalArgumentException("template: unexpected \"|\" in template clause")
        }
        let pipeline = templateParsePipeline(tokens, 2)
        return TemplateInvokeStmt(name: name, pipeline: Some(pipeline))
    }

    /// Parses optional `$var :=` / `$var =` prefix starting at [start].
    ///
    /// @throws IllegalArgumentException when the assignment prefix is malformed
    func parseOptionalVarPrefix(tokens: Array<TemplateToken>, start: Int64): (String, Bool, Int64) {
        if (start + 1 < tokens.size && tokens[start].kind == TK_VAR && (tokens[start + 1].kind == TK_DECLARE || tokens[start + 1].kind == TK_ASSIGN)) {
            return (tokens[start].text, tokens[start + 1].kind == TK_DECLARE, start + 2)
        }
        return ("", false, start)
    }

    /// @throws IllegalArgumentException when an action is malformed or unsupported
    func parseAction(tokens: Array<TemplateToken>, allowDefine: Bool): TemplateStmt {
        let first = tokens[0]
        if (first.kind == TK_IDENT) {
            if (first.text == "if") {
                return parseIf(tokens, 1)
            }
            if (first.text == "range") {
                return parseRange(tokens)
            }
            if (first.text == "with") {
                return parseWith(tokens, 1)
            }
            if (first.text == "else" || first.text == "end") {
                throw IllegalArgumentException("template: unexpected ${first.text}")
            }
            if (first.text == "break" || first.text == "continue") {
                return parseLoopControl(tokens, first.text)
            }
            if (first.text == "define") {
                return parseDefine(tokens, allowDefine)
            }
            if (first.text == "block") {
                return parseBlockAction(tokens)
            }
            if (first.text == "template") {
                return parseTemplateAction(tokens)
            }
        }
        if (first.kind == TK_VAR && tokens.size > 1 && (tokens[1].kind == TK_DECLARE || tokens[1].kind == TK_ASSIGN)) {
            let pipeline = templateParsePipeline(tokens, 2)
            return TemplateAssignStmt(name: first.text, declare: tokens[1].kind == TK_DECLARE, pipeline: pipeline)
        }
        return TemplateOutputStmt(pipeline: templateParsePipeline(tokens, 0))
    }

    /// @throws IllegalArgumentException when the if action or its branch actions are malformed
    func parseIf(tokens: Array<TemplateToken>, start: Int64): TemplateIfStmt {
        let prefix = parseOptionalVarPrefix(tokens, start)
        let cond = templateParsePipeline(tokens, prefix[2])
        let thenBody = parseBlock(["else", "end"], false)
        let keyword = stopKeyword
        let elseBody = ArrayList<TemplateStmt>()
        if (keyword == "else") {
            let elseTokens = stopTokens
            if (elseTokens.size >= 2 && elseTokens[1].kind == TK_IDENT && elseTokens[1].text == "if") {
                elseBody.add(parseIf(elseTokens, 2))
            } else if (elseTokens.size == 1) {
                for (stmt in parseBlock(["end"], false)) {
                    elseBody.add(stmt)
                }
            } else {
                throw IllegalArgumentException("template: unexpected tokens after else")
            }
        } else if (stopTokens.size != 1) {
            throw IllegalArgumentException("template: unexpected tokens after end")
        }
        return TemplateIfStmt(varName: prefix[0], varDeclare: prefix[1], cond: cond, thenBody: thenBody, elseBody: elseBody)
    }

    /// @throws IllegalArgumentException when the with action or its branch actions are malformed
    func parseWith(tokens: Array<TemplateToken>, start: Int64): TemplateWithStmt {
        let prefix = parseOptionalVarPrefix(tokens, start)
        let pipeline = templateParsePipeline(tokens, prefix[2])
        let body = parseBlock(["else", "end"], false)
        let keyword = stopKeyword
        let elseBody = ArrayList<TemplateStmt>()
        if (keyword == "else") {
            if (stopTokens.size != 1) {
                throw IllegalArgumentException("template: unexpected tokens after else")
            }
            for (stmt in parseBlock(["end"], false)) {
                elseBody.add(stmt)
            }
        } else if (stopTokens.size != 1) {
            throw IllegalArgumentException("template: unexpected tokens after end")
        }
        return TemplateWithStmt(varName: prefix[0], varDeclare: prefix[1], pipeline: pipeline, body: body, elseBody: elseBody)
    }

    /// @throws IllegalArgumentException when the range action or its branch actions are malformed
    func parseRange(tokens: Array<TemplateToken>): TemplateRangeStmt {
        var indexVar = ""
        var valueVar = ""
        var declare = true
        var start = 1
        if (tokens.size > 2 && tokens[1].kind == TK_VAR && (tokens[2].kind == TK_DECLARE || tokens[2].kind == TK_ASSIGN)) {
            valueVar = tokens[1].text
            declare = tokens[2].kind == TK_DECLARE
            start = 3
        } else if (tokens.size > 4 && tokens[1].kind == TK_VAR && tokens[2].kind == TK_COMMA && tokens[3].kind == TK_VAR && (tokens[4].kind == TK_DECLARE || tokens[4].kind == TK_ASSIGN)) {
            indexVar = tokens[1].text
            valueVar = tokens[3].text
            declare = tokens[4].kind == TK_DECLARE
            start = 5
        }
        let pipeline = templateParsePipeline(tokens, start)
        rangeDepth++
        let body = parseBlock(["else", "end"], false)
        rangeDepth--
        let keyword = stopKeyword
        let elseBody = ArrayList<TemplateStmt>()
        if (keyword == "else") {
            if (stopTokens.size != 1) {
                throw IllegalArgumentException("template: unexpected tokens after else")
            }
            for (stmt in parseBlock(["end"], false)) {
                elseBody.add(stmt)
            }
        } else if (stopTokens.size != 1) {
            throw IllegalArgumentException("template: unexpected tokens after end")
        }
        return TemplateRangeStmt(indexVar: indexVar, valueVar: valueVar, varDeclare: declare, pipeline: pipeline, body: body, elseBody: elseBody)
    }
}

/// Parses a template string into root statements and named template definitions.
///
/// @throws IllegalArgumentException when the template syntax is invalid
func templateParse(source: String): TemplateSet {
    let parser = TemplateParser(chunks: templateScanChunks(source))
    return parser.parseAll()
}
