# Kubernetes Platform Bootstrap

Production-ready EKS platform with GitOps, service mesh, autoscaling, and observability.

## Architecture

```mermaid
graph TB
    subgraph AWS["AWS Cloud"]
        subgraph VPC["VPC (Multi-AZ)"]
            subgraph EKS["EKS Cluster"]
                ArgoCD["ArgoCD<br/>GitOps Engine"]
                Istio["Istio<br/>Service Mesh"]
                Karpenter["Karpenter<br/>Autoscaler"]
                subgraph Observability["Observability Stack"]
                    Prometheus["Prometheus"]
                    Grafana["Grafana"]
                end
                Workloads["Application Workloads"]
            end
            ALB["Application Load Balancer"]
        end
        ECR["ECR Registry"]
        CloudWatch["CloudWatch"]
    end
    
    GitHub["GitHub Repository"] -->|GitOps Sync| ArgoCD
    ArgoCD -->|Deploy| Workloads
    Istio -->|Traffic Management| Workloads
    Karpenter -->|Scale Nodes| EKS
    Prometheus -->|Metrics| Grafana
    ALB -->|Ingress| Istio
    Prometheus -->|Export| CloudWatch
```

## Features

- **GitOps-driven** — ArgoCD app-of-apps pattern for declarative deployments
- **Service Mesh** — Istio for mTLS, traffic management, and observability
- **Intelligent Autoscaling** — Karpenter for just-in-time node provisioning
- **Full Observability** — Prometheus + Grafana with pre-built dashboards
- **Security First** — Network policies, pod security standards, IRSA
- **Infrastructure as Code** — Terraform for reproducible infrastructure

## Quick Start

```bash
# 1. Configure AWS credentials
export AWS_PROFILE=your-profile
export AWS_REGION=eu-west-1

# 2. Deploy infrastructure
make init
make plan
make deploy

# 3. Bootstrap platform components
make bootstrap

# 4. Access ArgoCD UI
make argocd-password
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

## Prerequisites

- AWS CLI v2 configured with appropriate permissions
- Terraform >= 1.5
- kubectl >= 1.28
- Helm >= 3.12
- ArgoCD CLI (optional)

## Repository Structure

```
├── infrastructure/terraform/   # EKS cluster and networking
├── platform/                   # Platform components (ArgoCD, Istio, etc.)
├── workloads/                  # Application deployments
└── docs/                       # Architecture and onboarding docs
```

## Documentation

- [Architecture Decision Record](docs/architecture.md)
- [Team Onboarding Guide](docs/onboarding.md)

## License

Apache License 2.0 — See [LICENSE](LICENSE) for details.
