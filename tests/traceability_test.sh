#!/usr/bin/env bash
# Tests for kit/scripts/sdd/traceability.sh: only a live test counts as coverage.
set -uo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/sdd-trace.XXXXXX")"; trap 'rm -rf "$TMP"' EXIT
pass=0 fail=0 n=0
# case_ <covered|missing> <file name> <content>; the rule is always AUTH-R001
case_() {
  n=$((n + 1)); local d="$TMP/$n" out got
  mkdir -p "$d/scripts" "$d/docs/specs/auth" "$d/test"; cp -R "$HERE/kit/scripts/sdd" "$d/scripts/"
  printf 'DOCS_DIR=docs\nTEST_DIR=test\nTEST_GLOB="*"\n' > "$d/scripts/sdd/sdd.conf"
  printf '| ID | Pri | Statement | Source | Status |\n|---|---|---|---|---|\n| `AUTH-R001` | MUST | a | USER | %s |\n' "${STATUS:-ready}" > "$d/docs/specs/auth/spec.md"
  printf '%s\n' "$3" > "$d/test/$2"
  out="$(bash "$d/scripts/sdd/traceability.sh" --strict 2>&1)"; got=$?
  case "$got:$out" in 0:*"Covered: 1"*) got=covered ;; 1:*"MISSING test for AUTH-R001"*) got=missing ;; *) got="exit $got: $out" ;; esac
  if [[ "$got" == "$1" ]]; then pass=$((pass + 1)); else
    fail=$((fail + 1)); printf 'FAIL want=%s got=%s %s: %s\n' "$1" "$got" "$2" "$3"; fi
}
# Dart
case_ covered a_test.dart "test('AUTH-R001.S1 x', () { expect(1, 1); });"
case_ covered a_test.dart "testWidgets(\"AUTH-R001 x\", (t) async {}, skip: false);"
case_ covered a_test.dart "test('AUTH-R001 x', () {}, skip: Platform.isWindows ? 'no' : null);"
case_ covered a_test.dart "final u = 'http://x'; test('AUTH-R001 x', () {});"
case_ covered a_test.dart "final s = '\${m['k']} // no comment'; test('AUTH-R001 x', () {});"
case_ covered a_test.dart "test('OTHER', () {}, skip: true); test('AUTH-R001 x', () {});"
case_ covered a_test.dart "test('AUTH-R001 x', () { repo.list(skip: true); });"
case_ covered a_test.dart "for (final id in ['AUTH-R001']) { test('\$id x', () {}); }"
case_ missing a_test.dart "// TODO AUTH-R001"
case_ missing a_test.dart "/// AUTH-R001"
case_ missing a_test.dart "/* a /* nested */ AUTH-R001 */"
case_ missing a_test.dart "// test('AUTH-R001 x', () {});"
case_ missing a_test.dart "test('AUTH-R001 x', () { f(')'); }, skip: true);"
case_ missing a_test.dart "test('AUTH-R001 x', () {}, skip: 'later');"
case_ missing a_test.dart "group('g', () { test('AUTH-R001 x', () {}); }, skip: true);"
case_ missing a_test.dart $'@Skip(\'flaky\')\nlibrary;\nvoid main() { test(\'AUTH-R001 x\', () {}); }'
case_ missing a_test.dart "test('AUTH-R0010 x', () {});"
case_ missing a_test.dart "test('XAUTH-R001 x', () {});"
# JS / TS
case_ covered a.test.ts "it('AUTH-R001 x', () => {});"
case_ covered a.test.ts "it.each([1])('AUTH-R001 %s', () => {});"
case_ covered a.test.ts "const re = /['\"]/; it('AUTH-R001 x', () => {});"
case_ covered a.test.ts "const t = \`\${f(\"\`\")} // x\`; it('AUTH-R001 x', () => {});"
case_ covered a.test.ts "it.skip('other', () => {}); it('AUTH-R001 x', () => {});"
case_ missing a.test.ts "it.skip('AUTH-R001 x', () => {});"
case_ missing a.test.ts "test.todo('AUTH-R001 x');"
case_ missing a.test.ts "xit('AUTH-R001 x', () => {});"
case_ missing a.test.ts "describe.skip('d', () => { it('AUTH-R001 x', () => {}); });"
case_ missing a.test.ts "it.skip.each([1])('AUTH-R001 %s', () => {});"
case_ missing a.test.ts "test('AUTH-R001 x', { skip: true }, () => {});"
case_ missing a.test.ts "/* it('AUTH-R001 x') */"
case_ covered a.test.ts "const s = {skip: true}; it('AUTH-R001 x', () => {});"
case_ covered a.test.tsx "it('AUTH-R001 x', () => { render(<p>Don't // stop</p>); });"
case_ covered a.test.ts "const n = a / b; it('AUTH-R001 x', () => {}); // c / d"
case_ missing a.test.ts "const u = 'http://x/*'; // AUTH-R001"
# Python
case_ covered test_a.py $'@pytest.mark.rule("AUTH-R001")\ndef test_x():\n    pass'
case_ covered test_a.py $'@pytest.mark.skipif(WIN, reason="x")\ndef test_x():\n    """AUTH-R001"""'
case_ covered test_a.py $'@pytest.mark.skip\ndef test_y():\n    pass\n\ndef test_x():\n    """AUTH-R001"""'
case_ covered test_a.py $'def test_AUTH_R001_S2_rejects():\n    pass'
case_ missing test_a.py $'def test_AUTH_R0010():\n    pass'
case_ missing test_a.py $'@pytest.mark.skip\ndef test_AUTH_R001():\n    pass'
case_ missing test_a.py '# AUTH-R001'
case_ missing test_a.py $'@pytest.mark.rule("AUTH-R001")\n@pytest.mark.skip(reason="later")\ndef test_x():\n    pass'
case_ missing test_a.py $'pytestmark = pytest.mark.skip\ndef test_x():\n    """AUTH-R001"""'
# HTML prototype, other languages
case_ covered index.html '<button data-rule="AUTH-R001 AUTH-R002">x</button>'
case_ missing index.html '<!-- data-rule="AUTH-R001" -->'
case_ missing index.html $'<script>\n// data-rule AUTH-R001\n</script>'
case_ covered ATest.kt 'fun `AUTH-R001 works`() {}'
case_ covered login.feature 'Scenario: AUTH-R001.S1 user logs in'
case_ missing login.feature '# Scenario: AUTH-R001.S1'
# A status written as code must not drop the rule from the check
STATUS='`ready`' case_ missing a_test.dart '// none'

echo "traceability: $pass passed, $fail failed"; [[ "$fail" -eq 0 ]]
