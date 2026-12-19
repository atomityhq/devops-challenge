
export AWS_ACCESS_KEY_ID := fake
export AWS_SECRET_ACCESS_KEY := fake
export AWS_DEFAULT_REGION := us-east-1

t: 
	terraform fmt
	terraform validate
	terraform plan

tt: 
	terraform fmt
	terraform validate
	terraform plan -var="ssh_allowed_cidr=203.0.113.0/24"

.PHONY: t tt
