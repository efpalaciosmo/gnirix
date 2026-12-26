.DEFAULT_GOAL := help
HARDWARE := hosts/desktop/hardware-configuration.nix

.PHONY: help switch update rollback check hardware

help: ## Show this list
	@awk -F':.*## ' '/^[a-z]+:.*## / {printf "  make %-10s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

switch: ## Apply the configuration
	nh os switch .

# Pushing the new lock file keeps the Sunday upgrade from going back to the
# older one on GitHub.
update: ## Update everything now and push flake.lock
	git pull --rebase --autostash
	nh os switch --update .
	flatpak update --user
	git diff --quiet flake.lock || { git commit -m "flake.lock: update inputs" flake.lock && git push; }

rollback: ## Go back to the previous generation
	sudo nixos-rebuild switch --rollback

check: ## Run the same checks as CI
	nix flake check -L

hardware: ## Regenerate the hardware configuration
	nixos-generate-config --no-filesystems --show-hardware-config > $(HARDWARE).new
	mv $(HARDWARE).new $(HARDWARE)
