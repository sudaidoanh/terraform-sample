ENV ?= staging
ENV_DIR := environments/$(ENV)
BACKEND_CONFIG ?= backend.hcl
TFVARS ?= terraform.tfvars

.PHONY: fmt fmt-check validate test lint docs init plan apply destroy clean

fmt:
	terraform fmt -recursive

fmt-check:
	terraform fmt -check -recursive

validate:
	@for dir in \
		environments/staging \
		environments/production \
		environments/azure-staging \
		environments/azure-production \
		examples/minimal-ecs-api \
		examples/static-frontend \
		examples/eks-baseline \
		examples/azure-container-api; do \
		echo "==> Validating $$dir"; \
		(cd $$dir && terraform init -backend=false -input=false >/dev/null && terraform validate); \
	done

test:
	@for dir in \
		modules/network \
		modules/ecs \
		modules/ecr \
		modules/s3 \
		modules/sqs \
		modules/secrets \
		environments/production \
		modules/azure/network \
		modules/azure/key-vault \
		modules/azure/storage \
		modules/azure/service-bus \
		environments/azure-production; do \
		echo "==> Testing $$dir"; \
		(cd $$dir && terraform init -backend=false -input=false >/dev/null && terraform test); \
	done

lint:
	tflint --init
	tflint --recursive --config="$(CURDIR)/.tflint.hcl"

docs:
	terraform-docs -c .terraform-docs.yml --recursive modules/

init:
	cd $(ENV_DIR) && terraform init -backend-config=$(BACKEND_CONFIG)

plan:
	cd $(ENV_DIR) && terraform plan -var-file=$(TFVARS) -out=tfplan

apply:
	cd $(ENV_DIR) && terraform apply tfplan

destroy:
	cd $(ENV_DIR) && terraform destroy -var-file=$(TFVARS)

clean:
	find environments examples modules -name ".terraform" -type d -prune -exec rm -rf {} +
	find environments -name "tfplan" -type f -delete
