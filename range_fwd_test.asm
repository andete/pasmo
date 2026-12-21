; A forward reference out of byte range is caught too.
	ld a, later
	org 300h
later:
	ret
