; Negative DS: $002B - $ is -1, that is DS 65535, which runs
; past FFFF. Must fail, not wrap around and give an empty image.
	org $002B
	nop
	ds $002B - $
