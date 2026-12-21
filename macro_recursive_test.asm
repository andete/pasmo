; Endless macro recursion is an error, not a stack overflow.
rec MACRO
	rec
	ENDM
	rec
