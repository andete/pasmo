; ORG back over code already emitted: fine by default, an error
; with --no-overwrite.
	org 0
	jp start
	nop
	org 1
	dw start
start:
	ret
