#!/bin/sh

kubectl delete configmap abot-config -n monitoring
kubectl create configmap abot-config --from-file=./settings.conf -n monitoring
