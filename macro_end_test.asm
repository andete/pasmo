; END inside a macro body ends the source in the middle of the
; expansion: a source error, not an internal one.
pm	MACRO
	END
	ENDM
	pm
