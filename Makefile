SHELL := /usr/bin/env bash

.PHONY: help lint syntax check test

help:
	@echo "Targets: lint syntax check test"

lint:
	yamllint .
	ansible-lint ansible/
	find scripts -type f -name '*.sh' -print0 | xargs -0 -r shellcheck

syntax:
	ansible-playbook -i ansible/inventory/lab.yml --syntax-check ansible/playbooks/site.yml

check:
	ansible-playbook -i ansible/inventory/lab.yml --check --diff ansible/playbooks/site.yml

test: lint syntax
