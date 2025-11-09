terraform apply -var="is_baking=false"

terraform destroy -var="is_baking=false"

minikube delete --all --purge

minikube start --driver=docker --cni=calico

kubectl cluster-info