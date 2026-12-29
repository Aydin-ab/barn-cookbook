PYTHON ?= python3
ZENSICAL ?= uvx zensical

.PHONY: check catalog serve

# Checks every recipe and view with Barn, failing on a warning too, and every recipe's README. BARN=/path/to/barn picks
# another Barn.
check:
	@scripts/check.sh
	@$(PYTHON) scripts/catalog.py

# Builds the catalog site into catalog/build/site.
catalog:
	@$(PYTHON) scripts/catalog.py catalog/build
	$(ZENSICAL) build --strict -f catalog/build/mkdocs.yml

# Previews the catalog at http://127.0.0.1:8001/barn-cookbook/.
serve:
	@$(PYTHON) scripts/catalog.py catalog/build
	$(ZENSICAL) serve -f catalog/build/mkdocs.yml -a 127.0.0.1:8001
