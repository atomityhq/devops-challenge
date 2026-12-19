
## 1. terraform - aws

constant testing with:
- `make t` or `terraform plan`
- `make tt` or `terraform plan -var="ssh_allowed_cidr=123.123.123.123/32"`

adapt terraform version and OS to the ones mentioned in the CI yml:
- terraform 1.12.0
- ubuntu 26.04 

## terraform.tf, provider.tf

**terraform.tf**: set terraform version + AWS required provider

**provider.tf**: set provider, skipping validation of credentials, etc etc
(although `export AWS_DEFAULT_REGION=us-east-1` updates the `AWS_REGION` var to `us-east-1`, as suggested by the subject, I decided to have region set to `eu-south-2` in the **provider.tf**  which is the nearest region close to me)

(`ami_id` set to ubuntu 26.04 amd cpu arch, for the region specified)

### main.tf, network.tf, variables.tf

**main.tf** -> describe ec2 instance here 
**network.tf** -> all resources regarding networking, vpc, subnet, sg, igw, rt
**variables.tf** -> update general variables here

create *resources* sequentially, config and update them as needed:
- "aws_instance"
- "aws_vpc"
- "aws_subnet"
- "aws_internet_gateway"
- "aws_route_table"
- "aws_route_table_association"
- "aws_security_group"

### output.tf

- set the `ec2.public_ip` as output on the `app_port`

--- 

## 2. user_data, cloud-init.yaml

### testing on a Ubuntu VM

requirements:
- git
- ssh
- docker.io
- ufw

steps to make current user use sudo without password:
```
sudo chmod +w /etc/sudoers

sudo vim /etc/sudoers
# replace `%sudo ALL=(ALL:ALL) ALL` for `%sudo   ALL=(ALL) NOPASSWD:ALL`

# exit session, try it out
# if it didn't work, try reboot
```

cmds:
- clone from garrotini branch PR:
```
sudo mkdir -p /opt/app
sudo git clone --branch intern-task-app https://github.com/garrotini/devops-challenge.git /opt/app
```

- enable docker, build image
```
sudo systemctl enable --now docker
sudo docker build -t intern-task-app:local /opt/app/intern-task-app
```

- write the systemd.service for intern-task-app
```
sudo vim /etc/systemd/system/intern-task-app.service  
```

```
[Unit]
# start after docker is available
Description=Intern Task App
Requires=docker.service
After=docker.service

[Service]
# app restarts on failure
Type=simple
Restart=always
RestartSec=3
ExecStart=/usr/bin/docker run --rm --name intern-task-app --network host -e PORT=8080 intern-task-app:local
ExecStop=/usr/bin/docker stop intern-task-app

[Install]
WantedBy=multi-user.target
```

- systemctl reload daemons, enable newly created service
```
sudo systemctl daemon-reload
sudo systemctl enable --now intern-task-app.service
# sudo systemctl status intern-task-app.service
# curl localhost:8080
# curl localhost:8080/healthz
```

- primary ufw setup
```
# deny incoming connections by default
sudo ufw default deny incoming
# allow outgoing connections for updates and downloads
sudo ufw default allow outgoing
```

- setup ufw to allow 8080
```
sudo ufw allow 8080/tcp
sudo ufw --force enable
# test on my machine, on the same subnet: 
# curl IP_ADDR:8080; curl IP_ADDR:8080/healthz
# test on a different VM, from a different subnet: 
# ping IP_ADDR; curl IP_ADDR:8080; curl IP_ADDR:8080/healthz
# test from inside an alpine:3.23 container, after `apk add curl`
```

### update main.tf

add `user_data` section to ec2 on **main.tf**

### create cloud-init.yaml

after testing it on a private VM, adapt the procedure to a cloud-init.yaml format file, following:
- https://developer.hashicorp.com/terraform/tutorials/provision/cloud-init
- https://www.sammeechward.com/cloud-init-and-terraform-with-aws
- https://docs.cloud-init.io/en/latest/reference/examples.html

## update CI.yml

- add yml file to path
- set working-dir
- add `terraform init` with proper flags!

## Makefile

as in the exercise before, I use Makefile to run personal scripts to test the code constantly while building the project

### AI usage

as this project involved a few concepts I had little experience with, AI was used to deeply understand and interpret Terraform-AWS provider and Cloud-Init documentation as well as Sam Meech-Ward youtube videos and text tutorials.
Opencode's `Big Pickle` was a great partner while building and debugging this project
at the end of the project, it was used test all the code and suggest improvements


