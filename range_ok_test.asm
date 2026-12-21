; Values at the edges of the allowed ranges.
	db 255, -128, 0
	ld a, -1
	ld (ix+127), 0FFh
	ld a, (iy-128)
	dw 0FFFFh, 65535
	cp LOW 1234h
	ld a, fwd
	out (0FFh), a
fwd	equ 127
