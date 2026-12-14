#!/bin/bash
# 在 kubeadm 集群安装 metrics-server（含 --kubelet-insecure-tls 修补）
set -e

# 1. 下载官方部署清单
curl -fsSLO https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# 2. 部署
kubectl apply -f components.yaml

# 3. 给 metrics-server 追加 --kubelet-insecure-tls
#    （kubeadm 集群 kubelet 证书是自签的，不加会报 x509，Metrics API 一直不可用）
kubectl -n kube-system patch deployment metrics-server --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'

# 4. 等待就绪（首轮指标采集约需 30~60 秒）
kubectl -n kube-system rollout status deployment/metrics-server --timeout=300s

# 5. 验证
kubectl get pods -n kube-system -l k8s-app=metrics-server -o wide
kubectl top nodes
kubectl top pods
kubectl top pods --containers
