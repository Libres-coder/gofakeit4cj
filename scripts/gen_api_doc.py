# -*- coding: utf-8 -*-
"""Generate docs/api.md: a flat index of every public declaration in src/*.cj.

Usage:
    python scripts/gen_api_doc.py [project_dir] [out.md]
"""
import glob
import os
import re
import sys

PROJ = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "..")
OUT = sys.argv[2] if len(sys.argv) > 2 else os.path.join(PROJ, "docs", "api.md")

DOMAIN = {
    "faker.cj": "核心随机源与数值原语",
    "string.cj": "字符串、模式替换与 UUID",
    "person.cj": "人物",
    "address.cj": "地址",
    "internet.cj": "互联网",
    "lorem.cj": "Lorem 文本、名言与问题",
    "color.cj": "颜色",
    "phone.cj": "电话",
    "datetime.cj": "日期时间",
    "finance.cj": "金融（货币、信用卡、条形码）",
    "business.cj": "商业（公司、商品）",
    "upstream_more.cj": "上游扩展方法（数值 / 平台 / UA / 游戏 / 语言 / 短语等）",
    "upstream_template.cj": "模板引擎（92 token）与文本 / 错误 / 产品 / 支付 / 加权采样",
    "upstream_structs.cj": "结构体数据类（*Info）与工厂方法",
    "upstream_pick.cj": "上游词表 pick 方法（脚本生成，156 个）",
    "upstream_extra.cj": "补充上游函数（泛型洗牌 / map 采样 / 分类索引 / 队伍均分 / ISBN）",
    "isbn_options.cj": "ISBN 选项（ProductISBN 参数）",
    "format_options.cj": "格式生成器选项（CSV/JSON/XML/SQL/FixedWidth）",
    "csv.cj": "CSV 生成器",
    "json.cj": "JSON 生成器",
    "xml.cj": "XML 生成器",
    "sql.cj": "SQL 生成器",
    "fixed_width.cj": "FixedWidth 表格生成器",
    "regex.cj": "RE2 子集正则解析与随机生成",
    "map.cj": "随机 Map 生成",
    "lookup.cj": "lookup 注册表与 Info/Param/MapParams/Field",
    "lookup_builtin.cj": "内置 lookup 元数据（生成脚本生成）",
    "lookup_getters.cj": "Info 参数读取器（Get* 对应）",
    "lookup_generators.cj": "复杂内置 lookup 的 Generate 回调",
}

SKIP = {"upstream_data.cj"}

CLASS_RE = re.compile(r"^\s*public\s+(?:open\s+|abstract\s+|sealed\s+)?(class|struct|enum|interface)\s+([A-Za-z0-9_]+)", re.M)
FUNC_RE = re.compile(
    r"^\s*public\s+(?:static\s+|open\s+|override\s+)?(?:func|init)\s*([A-Za-z0-9_]*(?:<[^>{}]*>)?)\s*\(([^)]*)\)\s*(?::\s*([^{]+?))?\s*\{",
    re.M,
)


def norm(s: str) -> str:
    return re.sub(r"\s+", " ", s).strip()


def main() -> None:
    lines = [
        "# gofakeit4cj API 索引",
        "",
        "> 本文件由 `scripts/gen_api_doc.py` 自动生成，列出 `src/` 中全部 `public` 类型与函数签名。",
        "> 语义与上游 gofakeit 的逐函数对应关系见 [upstream-parity.md](upstream-parity.md)。",
        "",
    ]
    total_funcs = 0
    total_types = 0
    for path in sorted(glob.glob(os.path.join(PROJ, "src", "*.cj"))):
        name = os.path.basename(path)
        if name.endswith("_test.cj") or name in SKIP or name.startswith("data_"):
            continue
        src = open(path, encoding="utf-8").read()
        funcs = []
        for m in FUNC_RE.finditer(src):
            fname = m.group(1)
            params = norm(m.group(2))
            ret = norm(m.group(3) or "")
            if fname == "init":
                sig = f"init({params})"
            else:
                sig = f"{fname}({params})" + (f": {ret}" if ret else "")
            funcs.append(sig)
        types = [f"{kind} {tname}" for kind, tname in CLASS_RE.findall(src)]
        if not funcs and not types:
            continue
        title = DOMAIN.get(name, name)
        lines.append(f"## {name} — {title}")
        lines.append("")
        if types:
            total_types += len(types)
            lines.append("类型：" + "、".join(f"`{t}`" for t in types))
            lines.append("")
        if funcs:
            total_funcs += len(funcs)
            lines.append("<details open>")
            lines.append(f"<summary>{name} 公开函数（{len(funcs)}）</summary>")
            lines.append("")
            for sig in funcs:
                lines.append(f"- `{sig}`")
            lines.append("")
            lines.append("</details>")
            lines.append("")
    lines.insert(4, "")
    lines.insert(5, f"- 公开类型：**{total_types}** 个（含 `Faker` 类本体）；公开函数/构造/重载签名：**{total_funcs}** 个")
    lines.insert(6, "")
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print(f"types={total_types} funcs={total_funcs} -> {OUT}")


if __name__ == "__main__":
    main()
