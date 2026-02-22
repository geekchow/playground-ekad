terraform apply -var="is_baking=false"

terraform destroy -var="is_baking=false"

minikube delete --all --purge

minikube start --driver=docker --cni=calico

kubectl cluster-info

# install helm on ubuntu

sudo apt-get update
sudo apt-get install apt-transport-https software-properties-common --yes
curl -fsSL https://baltocdn.com/helm/signing.asc | sudo apt-key add -
sudo add-apt-repository "deb https://baltocdn.com/helm/stable/debian/ all main"
sudo apt-get update
sudo apt-get install helm