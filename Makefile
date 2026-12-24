.DEFAULT_GOAL := help

.PHONY: help install-base install-tools install-plugins status update


install-base: ## 1/3 Install packages and dotfiles before GitHub login
	mise trust
	mise bootstrap --skip tools,task --force-dotfiles

install-tools: ## 2/3 Install tools and skills after GitHub login
	mise bootstrap

install-plugins: ## 3/3 Install AI agent plugins after agent logins
	mise run setup-plugins

status: ## Check for unapplied bootstrap and dotfile changes
	mise bootstrap status --missing && mise dot status --missing

update: ## Update mise, managed tools, skills, and Homebrew packages
	mise self-update -y && mise bootstrap packages upgrade -y && mise up --bump --minimum-release-age=0

help: ## Show options
	@awk 'BEGIN { FS=":[[:space:]]*##[[:space:]]*" } /^[a-zA-Z_-]+:[[:space:]]*##[[:space:]]*/ { descriptions[$$1] = $$2; order[++count] = $$1 } END { for (i = 1; i <= count; i++) if (!(order[i] in first_seen)) first_seen[order[i]] = i; for (i = 1; i <= count; i++) { target = order[i]; if (first_seen[target] == i) printf "\033[36m%-20s\033[0m %s\n", target, descriptions[target] } }' $(MAKEFILE_LIST)

