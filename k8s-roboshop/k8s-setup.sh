#!/usr/bin/env bash

set -Eeuo pipefail

kubectl apply -f Namespace.yaml
kubectl apply -k "github.com/kubernetes-sigs/aws-ebs-csi-driver/deploy/kubernetes/overlays/stable/?ref=release-1.69"
eksctl utils associate-iam-oidc-provider --cluster roboshop-lab --approve
aws iam list-open-id-connect-providers
kubectl create namespace external-secrets
kubectl apply -f sa.yaml
helm repo add external-secrets https://charts.external-secrets.io
helm repo update
helm install external-secrets external-secrets/external-secrets -n external-secrets --create-namespace   --set serviceAccount.create=false --set serviceAccount.name=external-secrets
helm list -n external-secrets
kubectl get pods -n external-secrets
kubectl get deploy -n external-secrets
kubectl get crds | grep external-secrets
kubectl apply -f clustersecret.yaml
kubectl apply -f external-secret.yaml
kubectl get externalsecret -n roboshop
kubectl get secret mysql-secret -n roboshop -o yaml
for d in */; do kubectl apply -f "$d"; done
kubcetl config set-context --current -n roboshop
kubectl config set-context --current -n roboshop
kubectl get pods
helm repo add eks https://aws.github.io/eks-charts
helm repo update eks
kubectl create serviceaccount aws-load-balancer-controller -n kube-system
kubectl annotate serviceaccount aws-load-balancer-controller   -n kube-system   eks.amazonaws.com/role-arn=arn:aws:iam::373383135672:role/eksalbcontroller   --overwrite
helm install aws-load-balancer-controller eks/aws-load-balancer-controller   --namespace kube-system   --set clusterName=roboshop-lab   --set serviceAccount.create=false   --set serviceAccount.name=aws-load-balancer-controller
kubectl get deployment aws-load-balancer-controller -n kube-system
kubectl logs -n kube-system   deployment/aws-load-balancer-controller --tail=100
kubectl logs -n kube-system   deployment/aws-load-balancer-controller --tail=10
kubectl apply -f ingress.yaml
kubectl get ingress

