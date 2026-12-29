# -*- coding: utf-8 -*-
"""Generate src/test/upstream_pick_test.cj covering every method listed in scripts/generated_methods.json."""
import json, os, sys
proj = sys.argv[1]
methods = json.load(open(os.path.join(proj, 'scripts', 'generated_methods.json'), encoding='utf-8'))
chunks = [methods[i:i+40] for i in range(0, len(methods), 40)]
lines = ['package gofakeit4cj.test', '', 'import gofakeit4cj.*', '', 'import std.unittest.*', 'import std.unittest.testmacro.*', '']
lines.append('// AUTO-GENERATED coverage test for generated pick-based methods — do not edit by hand.')
lines.append('@Test')
lines.append('class UpstreamPickTest {')
for ci, chunk in enumerate(chunks):
    lines.append('    @TestCase')
    lines.append(f'    func testGeneratedPickMethods{ci + 1}(): Unit {{')
    lines.append(f'        let f = Faker({3000 + ci}u64)')
    for m in chunk:
        lines.append(f'        @Assert(f.{m}().size > 0)')
    lines.append('    }')
    lines.append('')
lines.append('}')
out = os.path.join(proj, 'src', 'test', 'upstream_pick_test.cj')
open(out, 'w', encoding='utf-8', newline='\n').write('\n'.join(lines) + '\n')
print('wrote', out, 'methods covered:', len(methods), 'cases:', len(chunks))
