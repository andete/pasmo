; Recursion that ends is fine: 500 levels.
cnt MACRO n
	IF n > 0
	db LOW n
	cnt n-1
	ENDIF
	ENDM
	cnt 500
