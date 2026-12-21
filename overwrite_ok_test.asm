; No address emitted twice: DS n,? and DB ? only reserve, gaps
; between ORGs are not emitted (and are 0 in the image), and the
; forward reference makes the passes differ.
	org 0
	jp later
	ds 5, ?
	db ?
	org 4
later:
	ret
	org 10
	db 2
