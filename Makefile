.PHONY: check

# Checks every recipe with Barn, in a scratch home. BARN=/path/to/barn picks another Barn.
check:
	@scripts/check.sh
