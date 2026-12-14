.PHONY: setup-hooks
setup-hooks:
	pre-commit install

.PHONY: install-pre-commit-hooks
install-pre-commit-hooks:
	pre-commit install

# Scripts in bin/ that get symlinked into BIN_DIR
BIN_DIR ?= $(HOME)/bin
SCRIPTS := dl

.PHONY: install
install:
	mkdir -p $(BIN_DIR)
	@for s in $(SCRIPTS); do \
		ln -sfn $(CURDIR)/bin/$$s $(BIN_DIR)/$$s && \
		echo "linked $(BIN_DIR)/$$s -> $(CURDIR)/bin/$$s"; \
	done

# Remove only links that point back into this repo
.PHONY: uninstall
uninstall:
	@for s in $(SCRIPTS); do \
		if [ "$$(readlink $(BIN_DIR)/$$s 2>/dev/null)" = "$(CURDIR)/bin/$$s" ]; then \
			rm $(BIN_DIR)/$$s && echo "removed $(BIN_DIR)/$$s"; \
		else \
			echo "skip $(BIN_DIR)/$$s (not a link to this repo)"; \
		fi; \
	done
