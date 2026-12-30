package gofakeit4cj

import std.collection.ArrayList
import std.collection.HashMap
import std.sort.sort

// Evaluator for the Go text/template subset used by Faker.template and
// Faker.markdown.

class TemplateUnknownExpr <: TemplateExpr {}

class TemplateUnknownStmt <: TemplateStmt {}

class TemplateScope {
    let parent: ?TemplateScope
    let values = HashMap<String, Any>()

    init(parent!: ?TemplateScope) {
        this.parent = parent
    }

    func define(name: String, value: Any): Unit {
        values.add(name, value)
    }

    /// @throws IllegalArgumentException when the variable was never declared
    func assign(name: String, value: Any): Unit {
        if (values.contains(name)) {
            values.add(name, value)
            return
        }
        match (parent) {
            case Some(outer) => outer.assign(name, value)
            case None => throw IllegalArgumentException("template: undefined variable: ${name}")
        }
    }

    func lookup(name: String): ?Any {
        match (values.get(name)) {
            case Some(value) => return Some(value)
            case None => ()
        }
        match (parent) {
            case Some(outer) => return outer.lookup(name)
            case None => return None
        }
    }
}

let TEMPLATE_MAX_DEPTH: Int64 = 1000
let TEMPLATE_FLOW_NORMAL: Int64 = 0
let TEMPLATE_FLOW_BREAK: Int64 = 1
let TEMPLATE_FLOW_CONTINUE: Int64 = 2

class TemplateEvalState {
    let faker: Faker
    let root: Any
    let funcs: HashMap<String, TemplateFunc>
    let templates: HashMap<String, ArrayList<TemplateStmt>>
    var depth: Int64 = 0

    init(faker!: Faker, root!: Any, funcs!: HashMap<String, TemplateFunc>, templates!: HashMap<String, ArrayList<TemplateStmt>> = HashMap<String, ArrayList<TemplateStmt>>()) {
        this.faker = faker
        this.root = root
        this.funcs = funcs
        this.templates = templates
    }
}

/// @throws IllegalArgumentException when a variable is undefined
func templateEvalExpr(expr: TemplateExpr, dot: Any, scope: TemplateScope, state: TemplateEvalState): Any {
    match (expr) {
        case literal: TemplateLiteralExpr => return literal.value
        case _: TemplateDotExpr => return dot
        case field: TemplateFieldExpr => return templateApplyFields(dot, field.fields)
        case variable: TemplateVarExpr =>
            let base = templateLookupVar(scope, variable.name)
            return templateApplyFields(base, variable.fields)
        case paren: TemplateParenExpr => return templateEvalPipeline(paren.pipeline, dot, scope, state)
        case call: TemplateCallExpr =>
            let args = ArrayList<Any>()
            for (arg in call.args) {
                args.add(templateEvalExpr(arg, dot, scope, state))
            }
            return templateInvoke(state, call.name, args.toArray())
        case _ => throw IllegalArgumentException("template: unknown expression")
    }
}

/// @throws IllegalArgumentException when a pipeline command is malformed
func templateEvalCommand(command: TemplateCommand, dot: Any, scope: TemplateScope, state: TemplateEvalState, piped: ?Any): Any {
    let args = ArrayList<Any>()
    for (argExpr in command.args) {
        args.add(templateEvalExpr(argExpr, dot, scope, state))
    }
    match (piped) {
        case Some(value) =>
            match (command.funcName) {
                case Some(name) =>
                    args.add(value)
                    return templateInvoke(state, name, args.toArray())
                case None => throw IllegalArgumentException("template: can't give argument to non-function")
            }
        case None => ()
    }
    match (command.funcName) {
        case Some(name) => return templateInvoke(state, name, args.toArray())
        case None =>
            match (command.single) {
                case Some(expr) => return templateEvalExpr(expr, dot, scope, state)
                case None => throw IllegalArgumentException("template: missing command")
            }
    }
}

func templateEvalPipeline(pipeline: TemplatePipeline, dot: Any, scope: TemplateScope, state: TemplateEvalState): Any {
    var piped: ?Any = None
    for (command in pipeline.commands) {
        let value = templateEvalCommand(command, dot, scope, state, piped)
        piped = Some(value)
    }
    return match (piped) {
        case Some(value) => value
        case None => ()
    }
}

/// @throws IllegalArgumentException when the range value is not iterable
func templateRangePairs(value: Any): Array<(Any, Any)> {
    let pairs = ArrayList<(Any, Any)>()
    match (value) {
        case _: Unit => return pairs.toArray()
        case map: HashMap<String, Any> =>
            let keys = ArrayList<String>()
            for (pair in map) {
                keys.add(pair[0])
            }
            let sorted = keys.toArray()
            sort(sorted)
            for (key in sorted) {
                match (map.get(key)) {
                    case Some(item) => pairs.add((key, item))
                    case None => ()
                }
            }
            return pairs.toArray()
        case _ => ()
    }
    match (templateArrayItems(value)) {
        case Some(items) =>
            for (i in 0..items.size) {
                pairs.add((i, items[i]))
            }
            return pairs.toArray()
        case None => ()
    }
    throw IllegalArgumentException("template: range can't iterate over value")
}

/// @throws IllegalArgumentException when a variable assignment targets an undefined variable
func templateAssignVar(target: TemplateScope, name: String, declare: Bool, value: Any): Unit {
    if (declare) {
        target.define(name, value)
    } else {
        target.assign(name, value)
    }
}

/// Executes a named template definition in a fresh scope with `$` bound to [dot].
///
/// @throws IllegalArgumentException when the template is missing or the recursion limit is exceeded
func templateExecuteNamed(state: TemplateEvalState, name: String, dot: Any, out: StringBuilder): Unit {
    if (state.depth >= TEMPLATE_MAX_DEPTH) {
        throw IllegalArgumentException("template: exceeded maximum template depth (${TEMPLATE_MAX_DEPTH})")
    }
    let stmts = match (state.templates.get(name)) {
        case Some(value) => value
        case None => throw IllegalArgumentException("template: template \"${name}\" not defined")
    }
    state.depth++
    let scope = TemplateScope(parent: None)
    scope.define("$", dot)
    templateEvalStatements(stmts, dot, scope, state, out)
    state.depth--
}

/// @throws IllegalArgumentException when a statement is malformed or its expression fails
func templateEvalStatements(stmts: ArrayList<TemplateStmt>, dot: Any, scope: TemplateScope, state: TemplateEvalState, out: StringBuilder): Int64 {
    for (stmt in stmts) {
        match (stmt) {
            case textStmt: TemplateTextStmt => out.append(textStmt.text)
            case _: TemplateNoopStmt => ()
            case _: TemplateBreakStmt => return TEMPLATE_FLOW_BREAK
            case _: TemplateContinueStmt => return TEMPLATE_FLOW_CONTINUE
            case invokeStmt: TemplateInvokeStmt =>
                let callDot = match (invokeStmt.pipeline) {
                    case Some(pipeline) => templateEvalPipeline(pipeline, dot, scope, state)
                    case None => ()
                }
                templateExecuteNamed(state, invokeStmt.name, callDot, out)
            case outputStmt: TemplateOutputStmt =>
                let value = templateEvalPipeline(outputStmt.pipeline, dot, scope, state)
                out.append(templateFormat(value))
            case assignStmt: TemplateAssignStmt =>
                let value = templateEvalPipeline(assignStmt.pipeline, dot, scope, state)
                templateAssignVar(scope, assignStmt.name, assignStmt.declare, value)
            case ifStmt: TemplateIfStmt =>
                let condScope = TemplateScope(parent: Some(scope))
                let condValue = templateEvalPipeline(ifStmt.cond, dot, condScope, state)
                if (ifStmt.varName != "") {
                    templateAssignVar(condScope, ifStmt.varName, ifStmt.varDeclare, condValue)
                }
                let branchScope = TemplateScope(parent: Some(condScope))
                var flow: Int64 = TEMPLATE_FLOW_NORMAL
                if (templateTruthy(condValue)) {
                    flow = templateEvalStatements(ifStmt.thenBody, dot, branchScope, state, out)
                } else {
                    flow = templateEvalStatements(ifStmt.elseBody, dot, branchScope, state, out)
                }
                if (flow != TEMPLATE_FLOW_NORMAL) {
                    return flow
                }
            case withStmt: TemplateWithStmt =>
                let condScope = TemplateScope(parent: Some(scope))
                let value = templateEvalPipeline(withStmt.pipeline, dot, condScope, state)
                if (withStmt.varName != "") {
                    templateAssignVar(condScope, withStmt.varName, withStmt.varDeclare, value)
                }
                let branchScope = TemplateScope(parent: Some(condScope))
                var flow: Int64 = TEMPLATE_FLOW_NORMAL
                if (templateTruthy(value)) {
                    flow = templateEvalStatements(withStmt.body, value, branchScope, state, out)
                } else {
                    flow = templateEvalStatements(withStmt.elseBody, dot, branchScope, state, out)
                }
                if (flow != TEMPLATE_FLOW_NORMAL) {
                    return flow
                }
            case rangeStmt: TemplateRangeStmt =>
                let value = templateEvalPipeline(rangeStmt.pipeline, dot, scope, state)
                let pairs = templateRangePairs(value)
                if (pairs.size == 0) {
                    let elseScope = TemplateScope(parent: Some(scope))
                    let flow = templateEvalStatements(rangeStmt.elseBody, dot, elseScope, state, out)
                    if (flow == TEMPLATE_FLOW_CONTINUE) {
                        return flow
                    }
                } else {
                    for (pair in pairs) {
                        let loopScope = TemplateScope(parent: Some(scope))
                        if (rangeStmt.indexVar != "") {
                            templateAssignVar(loopScope, rangeStmt.indexVar, rangeStmt.varDeclare, pair[0])
                        }
                        if (rangeStmt.valueVar != "") {
                            templateAssignVar(loopScope, rangeStmt.valueVar, rangeStmt.varDeclare, pair[1])
                        }
                        let bodyScope = TemplateScope(parent: Some(loopScope))
                        let flow = templateEvalStatements(rangeStmt.body, pair[1], bodyScope, state, out)
                        if (flow == TEMPLATE_FLOW_BREAK) {
                            break
                        }
                        if (flow == TEMPLATE_FLOW_CONTINUE) {
                            continue
                        }
                    }
                }
            case _ => throw IllegalArgumentException("template: unknown statement")
        }
    }
    return TEMPLATE_FLOW_NORMAL
}

func templateReplaceBackslashN(text: String): String {
    let runes = text.toRuneArray()
    let sb = StringBuilder(text.size + 1)
    var i = 0
    while (i < runes.size) {
        if (runes[i] == r'\\' && i + 1 < runes.size && runes[i + 1] == r'n') {
            sb.append("\n")
            i += 2
        } else {
            sb.append(runes[i])
            i++
        }
    }
    return sb.toString()
}

/// Renders [source] with the Go text/template subset.
///
/// @throws IllegalArgumentException when the template is empty, malformed or fails to execute
func templateRender(f: Faker, source: String, root: Any, funcs: HashMap<String, TemplateFunc>): String {
    if (source.size == 0) {
        throw IllegalArgumentException("template parameter is empty")
    }
    let parsed = templateParse(source)
    let state = TemplateEvalState(faker: f, root: root, funcs: funcs, templates: parsed.definitions)
    let scope = TemplateScope(parent: None)
    scope.define("$", root)
    let sb = StringBuilder()
    templateEvalStatements(parsed.root, root, scope, state, sb)
    return templateReplaceBackslashN(sb.toString())
}

extend Faker {
    /// Generates a document from a Go text/template subset.
    ///
    /// [options] carries the root data (`.Data`) and optional custom functions.
    /// The subset supports actions `{{...}}`, comments, whitespace trimming,
    /// variables, `if`/`else`/`end`, `range`/`else`/`end` with `break`/`continue`,
    /// `with`/`else`/`end`, pipelines, literals, field access, parenthesized
    /// sub-pipelines and the Faker methods and helpers mirrored from upstream
    /// `templateFuncMap`.
    ///
    /// @throws IllegalArgumentException when the template is empty, malformed or fails to execute
    public func template(template: String, options!: ?TemplateOptions = None): String {
        let opts = match (options) {
            case Some(value) => value
            case None => TemplateOptions()
        }
        return templateRender(this, template, opts, opts.funcs)
    }
}
