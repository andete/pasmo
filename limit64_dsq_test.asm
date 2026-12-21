; Uninitialized DS past FFFF, followed by code placed elsewhere.
	org $8000
	ds $9000, ?
	org 0
	db 1
