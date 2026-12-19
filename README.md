# GitOps with ArgoCD — demo platform

![ci](https://github.com/purushottam-borase/gitops-argocd-demo/actions/workflows/ci.yml/badge.svg)

GitOps delivery the way I run it in production: **Git is the source of truth**, ArgoCD reconciles
the cluster to it, and CI only builds images + bumps tags. Includes a canary-friendly rollout shape
and the GitHub Actions pipeline that feeds it.

## Flow
```
git push (app) -> GitHub Actions (build, scan, push image, bump tag in manifests)
                          |
                          v
              ArgoCD watches this repo -> syncs to EKS -> health checks gate the rollout
```

## What's here
- `k8s/` — Deployment (with readiness/liveness probes, resource limits, PDB), Service, Ingress
- `argocd/` — Application manifest (auto-sync, self-heal, prune)
- `.github/workflows/ci.yml` — build + Trivy scan + image tag bump commit
- Rollback = `git revert` (ArgoCD does the rest) — no kubectl surgery in prod

## Try it
```bash
kind create cluster
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl apply -f argocd/application.yaml
```

## Production notes
- Blue/green and canary both start from the same GitOps base; canary watches error rate + latency
  (golden signals) and auto-rolls-back on burn-rate breach
- This pattern took deployments from hours to minutes in my production work while holding 99.9% uptime

— Purushottam Borase · github.com/purushottam-borase
