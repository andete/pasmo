; Up to and including FFFF is fine: 2000h bytes.
	org $E000
	ds $1FFF, $FF
	db 1
	org $FFFF
	db 1
