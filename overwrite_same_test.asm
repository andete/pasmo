; Emitting the same value again is still emitting twice.
	org 0
	db 1, 2, 3
	org 1
	db 2
