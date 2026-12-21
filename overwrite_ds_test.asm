; DS with or without a fill value emits bytes: placing code over
; them is an overwrite.
	org 0
	ds 8
	org 4
	ret
