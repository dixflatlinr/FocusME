#!/bin/bash

###FocusME test suite
###Runs focusme against stub xdotool/xprop scripts and verifies every branch.

DIR=$(cd -- "$(dirname -- "$0")" && pwd)
FOCUSME="$DIR/focusme"

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

#stub xdotool/xprop driven by STUB_* env vars, logging their actions to $STUB_LOG
cat > "$T/xdotool" <<'EOF'
#!/bin/bash
case $1 in
    search) printf 'SEARCH %s\n' "$*" >> "$STUB_LOG"; printf '%s' "$STUB_FOUND" ;;
    getactivewindow) printf '%s' "$STUB_ACTIVE" ;;
    windowmap) printf 'MAPPED %s\n' "$2" >> "$STUB_LOG" ;;
    windowactivate) printf 'ACTIVATED %s\n' "$2" >> "$STUB_LOG" ;;
esac
EOF
cat > "$T/xprop" <<'EOF'
#!/bin/bash
printf 'WM_CLASS(STRING) = %s' "$STUB_ACTIVE_CLASS"
EOF
cat > "$T/myapp" <<'EOF'
#!/bin/bash
echo "LAUNCHED" >> "$STUB_LOG"
EOF
chmod +x "$T/xdotool" "$T/xprop" "$T/myapp"

export PATH="$T:$PATH" STUB_LOG="$T/log"
PASS=0
FAIL=0

#run one focusme invocation with the given stub state, return log + stderr
run () {
    : > "$STUB_LOG"
    export STUB_FOUND="$1" STUB_ACTIVE="$2" STUB_ACTIVE_CLASS="$3"
    shift 3
    "$FOCUSME" "$@" 2>"$T/err"
    sleep 0.3	#let a backgrounded launch write its log line
    printf 'log=[%s] stderr=[%s]' "$(cat "$STUB_LOG" 2>/dev/null | tr '\n' ';')" "$(cat "$T/err")"
}

#check <expected substring> <run output> <test name>
check () {
    if [[ $2 == *"$1"* ]]
    then
	PASS=$((PASS + 1))
    else
	FAIL=$((FAIL + 1))
	printf 'FAIL %s: wanted [%s] got [%s]\n' "$3" "$1" "$2"
    fi
}

L3=$'111\n222\n333'

check "LAUNCHED" "$(run "" 999 'x' foo myapp)" "no match -> launch"
check "ACTIVATED 333" "$(run "$L3" 999 '"x", "x"' foo myapp)" "found, not active -> activate"
check "LAUNCHED" "$(run "$L3" 111 '"x", "x"' foo myapp)" "found, active by id -> launch"
check "LAUNCHED" "$(run "$L3" 999 '"foo", "foo"' foo myapp)" "found, active by class -> launch"
check "Command not found" "$(run "" 999 'x' foo nonexistentcmd)" "missing command -> error"
check "ACTIVATED 333" "$(run "$L3" 222 '"foo", "foo"' -n foo myapp)" "-n: active in middle -> next"
check "ACTIVATED 111" "$(run "$L3" 333 '"foo", "foo"' -n foo myapp)" "-n: active last -> wrap to first"
check "ACTIVATED 111" "$(run "$L3" 999 '"foo", "foo"' -n foo myapp)" "-n: active not in list -> first"
check "MAPPED 333" "$(run "$L3" 999 '"x", "x"' -a foo myapp)" "-a: map before activate"
check "Unknown option" "$(run "$L3" 999 'x' -x foo myapp)" "unknown flag -> error"
check "LAUNCHED" "$(run "" 999 'x' -n foo myapp)" "-n: no match -> launch"
check 'c\+\+' "$(run "" 999 'x' 'c++' true)" "pattern c++ escaped"
check 'geany\(1\)' "$(run "" 999 'x' 'geany(1)' true)" "pattern geany(1) escaped"
check 'foo' "$(run "" 999 'x' 'foo' true)" "plain pattern unchanged"
check "ACTIVATED 333" "$(run "$L3" 222 '"foo", "foo"' -a -n foo myapp)" "-a -n combined: map + cycle"

printf '%s\n' "$PASS passed, $FAIL failed"
[[ $FAIL -eq 0 ]]
