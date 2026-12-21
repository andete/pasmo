#!/bin/sh

BIN="asmtested.bin"
SYM="asmtested.sym"

PASMO=./pasmo

count=0

ok ( )
{
    local r
    if [ $1 -ne 0 ]
    then
        r='not '
    fi
    count=$((count + 1))
    echo $r'ok '$count - $2
}

assemble ()
{
    local prog
    prog=$1
    shift
    ${PASMO} $@ $prog $BIN
    ok $? "Assembled $prog"
}

assemble_failed ()
{
    local prog
    prog=$1
    shift
    ${PASMO} $@ $prog $BIN
    ok $((! $?)) "Assemble failed $prog"
}

echo '1..83'

${PASMO} all.asm $BIN
cmp -s $BIN all.check
ok $? 'Assembled all.asm'

${PASMO} --86 --equ ONLY86 all.asm $BIN
ok $? 'Assembled all 86'

${PASMO} tmacro.asm $BIN
ok $? 'Assembled tmacro.asm'

assemble local.asm

assemble undoc.asm

assemble if_test.asm

assemble defl_test.asm

${PASMO} --prl defl_test.asm $BIN
ok $? 'Assembled defl_test.asm to prl'

#${PASMO} --equ condition=1 if_unclosed_test.asm $BIN
#ok $((! $?)) 'Assemble failed if_unclosed_test.asm active'

assemble_failed if_unclosed_test.asm --equ condition=1

${PASMO} --equ condition=0 if_unclosed_test.asm $BIN
ok $((! $?)) 'Assemble failed if_unclosed_test.asm not active'

${PASMO} --equ condition=1 else_unclosed_test.asm $BIN
ok $((! $?)) 'Assemble failed else_unclosed_test.asm not active'

${PASMO} --equ condition=0 else_unclosed_test.asm $BIN
ok $((! $?)) 'Assemble failed else_unclosed_test.asm active'

assemble proc_test.asm

${PASMO} proc_unclosed_test.asm $BIN $SYM
ok $((! $?)) 'Assemble failed proc_unclosed_test.asm'

${PASMO} rept_test.asm $BIN $SYM
ok $? 'Assembled rept_test.asm'

${PASMO} rept_unclosed_test.asm $BIN $SYM
ok $((! $?)) 'Assemble failed rept_unclosed_test.asm'

${PASMO} rept_exitm_unclosed_test.asm $BIN $SYM
ok $((! $?)) 'Assemble failed rept_exitm_unclosed_test.asm'

${PASMO} irp_unclosed_test.asm $BIN $SYM
ok $((! $?)) 'Assemble failed irp_unclosed_test.asm'

${PASMO} irp_exitm_unclosed_test.asm $BIN $SYM
ok $((! $?)) 'Assemble failed irp_exitm_unclosed_test.asm'

${PASMO} macro_unclosed_test.asm $BIN
ok $((! $?)) 'Assemble failed macro_unclosed_test.asm'

${PASMO} macro_endp_test.asm $BIN
ok $((! $?)) 'Assemble failed macro_endp_test.asm'

${PASMO} --alocal autolocal_test.asm $BIN
ok $? 'Assembled autolocal_test.asm'

${PASMO} -I testaux include_test.asm $BIN
ok $? 'Assembled include_test.asm'

${PASMO} include_bad_test.asm $BIN
ok $((! $?)) 'Assemble failed include_bad_test.asm'

${PASMO} -I ./somedir include_notfound_test.asm $BIN
ok $((! $?)) 'Assemble failed include_notfound_test.asm'

${PASMO} -v -d --bin --public -B -- public_test.asm $BIN $SYM
ok $? 'Assembled public_test.asm'

${PASMO}
ok $((! $?)) 'Usage'

${PASMO} all.asm
ok $((! $?)) 'Output file required'

${PASMO} --notavalidoption
ok $((! $?)) 'Invalid option'

${PASMO} -I
ok $((! $?)) 'Option -I needs argument'

${PASMO} --equ
ok $((! $?)) 'Option --equ needs argument'

${PASMO} --name
ok $((! $?)) 'Option --name needs argument'

${PASMO} --tapbas black.asm black.tap
ok $? 'Generate tapbas'

${PASMO} --tap black.asm black.tap
ok $? 'Generate tap'

${PASMO} --tzx black.asm black.tzx
ok $? 'Generate tzx'

${PASMO} --cdt --name blackisblackisblack --equ CPC --equ NODELAY black.asm black.cdt
ok $? 'Generate cdt'

# Add pad to use more than one block
${PASMO} --cdtbas --equ CPC --equ NODELAY --equ WITH_PAD=3000 black.asm black.cdt
ok $? 'Generate cdtbas'

# Test name longer than max in header
${PASMO} --tzxbas --name blackisblack black.asm black.tzx
ok $? 'Generate tzxbas'

${PASMO} --plus3dos --pass3 black.asm black.p3d
ok $? 'Generate plus3dos'

${PASMO} --amsdos --equ CPC --equ NODELAY black.asm black.ams
ok $? 'Generate amsdos'

# Test name without dot
${PASMO} --amsdos --name blackisblackisblack --w8080 --werror --equ USEHL --equ USEJP --equ CPC --equ LOOP --equ NODELAY black.asm black.ams
ok $? 'Generate amsdos with name'

${PASMO} incbin_test.asm $BIN
cmp -s $BIN all.check
ok $? 'Assembled incbin_test.asm'

# 64KB limit: passing FFFF is an error and writes no object file.

for t in limit64_ds_test limit64_db_test limit64_instr_test limit64_dsq_test
do
    rm -f $BIN
    ${PASMO} --bin $t.asm $BIN
    ok $((! $?)) "Assemble failed $t.asm"
    test ! -e $BIN
    ok $? "No object file for $t.asm"
done

${PASMO} --bin limit64_ok_test.asm $BIN
test $? -eq 0 && test $(wc -c < $BIN) -eq 8192
ok $? 'Assembled limit64_ok_test.asm up to FFFF'

${PASMO} --bin limit64_full_test.asm $BIN
test $? -eq 0 && test $(wc -c < $BIN) -eq 65536
ok $? 'Assembled limit64_full_test.asm, full 64KB'

rm -f black.tap
${PASMO} --tap limit64_full_test.asm black.tap
test $? -ne 0 && test ! -e black.tap
ok $? 'Full 64KB does not fit tap, no object file'

${PASMO} --bin limit64_ok_test.asm $BIN 2>&1 | grep -q 64KB
ok $((! $?)) 'No 64KB message for limit64_ok_test.asm'

# --no-overwrite: emitting an address twice is an error.

${PASMO} --bin overwrite_code_test.asm $BIN
ok $? 'Assembled overwrite_code_test.asm without --no-overwrite'

for t in overwrite_code_test overwrite_same_test overwrite_ds_test
do
    rm -f $BIN
    ${PASMO} --no-overwrite --bin $t.asm $BIN
    ok $((! $?)) "Assemble failed $t.asm with --no-overwrite"
done

test ! -e $BIN
ok $? 'No object file for overwrite_ds_test.asm'

${PASMO} --no-overwrite --bin overwrite_ok_test.asm $BIN
cmp -s $BIN overwrite_ok_test.check
ok $? 'Assembled overwrite_ok_test.asm with --no-overwrite'

${PASMO} --no-overwrite --bin overwrite_code_test.asm $BIN 2>&1 |
    grep -q 'Address 0001 already emitted on line 4 of file overwrite_code_test.asm, emitted again  on line 7 of file overwrite_code_test.asm'
ok $? 'Overwrite error names both lines'

# Values out of range are errors, not silently truncated.

for t in range_db_test range_neg_test range_ld_test range_fwd_test \
    range_ixn_test range_port_test range_ds_test range_offset_test \
    range_number_test range_decimal_test
do
    ${PASMO} --bin $t.asm $BIN
    ok $((! $?)) "Assemble failed $t.asm"
done

${PASMO} --bin range_ok_test.asm $BIN
cmp -s $BIN range_ok_test.check
ok $? 'Assembled range_ok_test.asm'

# Robustness: recursion, LOCAL placement, shift counts.

${PASMO} --bin include_self_test.asm $BIN
ok $((! $?)) 'Assemble failed include_self_test.asm'

${PASMO} --bin include_cycle_test.asm $BIN
ok $((! $?)) 'Assemble failed include_cycle_test.asm'

${PASMO} --bin macro_recursive_test.asm $BIN > /dev/null 2>&1
ok $((! $?)) 'Assemble failed macro_recursive_test.asm'

${PASMO} --bin macro_deep_test.asm $BIN
test $? -eq 0 && test $(wc -c < $BIN) -eq 500
ok $? 'Assembled macro_deep_test.asm'

${PASMO} --bin local_outside_test.asm $BIN 2>&1 | grep -q 'LOCAL outside of PROC or MACRO'
ok $? 'Assemble failed local_outside_test.asm'

${PASMO} --bin shift_test.asm $BIN
cmp -s $BIN shift_test.check
ok $? 'Assembled shift_test.asm'

${PASMO} --bin include_self_test.asm $BIN 2>&1 | grep -q "Recursive INCLUDE of 'include_self_test.asm'"
ok $? 'Recursive INCLUDE message'

${PASMO} --bin macro_end_test.asm $BIN 2>&1 | grep -q '^ERROR: MACRO without ENDM'
ok $? 'END inside a macro is a source error'

${PASMO} --bin sharp_test.asm $BIN 2>&1 | grep -q '^ERROR: Invalid use of ##  on line 3'
ok $? 'Invalid ## is a source error'

# Intel HEX near the top of memory: no data used to be written
# when code ended at FFFF, and the output never ended just below.

${PASMO} --hex hex_top_test.asm asmtested.hex
cmp -s asmtested.hex hex_top_test.check
ok $? 'Generate hex up to FFFF'

${PASMO} --hex hex_wrap_test.asm asmtested.hex
cmp -s asmtested.hex hex_wrap_test.check
ok $? 'Generate hex ending below FFFF'
rm -f asmtested.hex

# End
