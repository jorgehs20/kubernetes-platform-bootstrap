.PHONY: init plan deploy destroy bootstrap validate clean argocd-password

TERRAFORM_DIR := infrastructure/terraform
CLUSTER_NAME := eks-platform
AWS_REGION := eu-west-1

# Terraform commands
init:
	cd $(TERRAFORM_DIR) && terraform init

plan:
	cd $(TERRAFORM_DIR) && terraform plan -out=tfplan

deploy:
	cd $(TERRAFORM_DIR) && terraform apply tfplan
	@echo "Updating kubeconfig..."
	aws eks update-kubeconfig --name $(CLUSTER_NAME) --region $(AWS_REGION)

destroy:
	@echo "WARNING: This will destroy all infrastructure!"
	@read -p "Are you sure? [y/N] " confirm && [ "$$confirm" = "y" ]
	cd $(TERRAFORM_DIR) && terraform destroy -auto-approve

# Platform bootstrap
bootstrap: bootstrap-argocd bootstrap-istio bootstrap-observability
	@echo "Platform bootstrap complete!"

bootstrap-argocd:
	kubectl apply -f platform/argocd/install.yaml
	@echo "Waiting for ArgoCD to be ready..."
	kubectl wait --for=condition=available deployment/argocd-server -n argocd --timeout=300s
	kubectl apply -f platform/argocd/app-of-apps.yaml

bootstrap-istio:
	helm repo add istio https://istio-release.storage.googleapis.com/charts
	helm repo update
	helm install istio-base istio/base -n istio-system --create-namespace
	helm install istiod istio/istiod -n istio-system --wait
	kubectl apply -f platform/istio/gateway.yaml

bootstrap-observability:
	helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
	helm repo add grafana https://grafana.github.io/helm-charts
	helm repo update
	helm install prometheus prometheus-community/kube-prometheus-stack \
		-n monitoring --create-namespace \
		-f platform/observability/prometheus/values.yaml
	helm install grafana grafana/grafana \
		-n monitoring \
		-f platform/observability/grafana/values.yaml

# Validation
validate:
	cd $(TERRAFORM_DIR) && terraform validate
	kubectl get nodes
	kubectl get pods -A | grep -E "(argocd|istio|prometheus|grafana)"
	@echo "Validation complete!"

# Utilities
argocd-password:
	@kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d && echo

clean:
	cd $(TERRAFORM_DIR) && rm -f tfplan .terraform.lock.hcl
	cd $(TERRAFORM_DIR) && rm -rf .terraform/

fmt:
	cd $(TERRAFORM_DIR) && terraform fmt -recursive

lint:
	cd $(TERRAFORM_DIR) && tflint --recursive
	helm lint platform/observability/prometheus/values.yaml
	helm lint platform/observability/grafana/values.yaml
