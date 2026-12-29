ENV ?= staging
ENV_DIR := environments/$(ENV)
BACKEND_CONFIG ?= backend.hcl
TFVARS ?= terraform.tfvars

.PHONY: fmt fmt-check validate init plan apply destroy clean

fmt:
	terraform fmt -recursive

fmt-check:
	terraform fmt -check -recursive

validate:
	@for dir in environments/staging environments/production; do \
		echo "==> Validating $$dir"; \
		(cd $$dir && terraform init -backend=false -input=false >/dev/null && terraform validate); \
	done

init:
	cd $(ENV_DIR) && terraform init -backend-config=$(BACKEND_CONFIG)

plan:
	cd $(ENV_DIR) && terraform plan -var-file=$(TFVARS) -out=tfplan

apply:
	cd $(ENV_DIR) && terraform apply tfplan

destroy:
	cd $(ENV_DIR) && terraform destroy -var-file=$(TFVARS)

clean:
	find environments -name ".terraform" -type d -prune -exec rm -rf {} +
	find environments -name "tfplan" -type f -delete
