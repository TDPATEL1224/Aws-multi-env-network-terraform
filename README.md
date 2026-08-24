# Multi-Environment AWS Network with Terraform

Modular Terraform that provisions two isolated AWS environments — a routable **nonprod** network and a locked-down, private-only **prod** network — connected over VPC peering, with independently managed state for every layer.

![Architecture](docs/architecture.png)

![Terraform](https://img.shields.io/badge/Terraform-1.5%2B-844FBA?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-VPC%20%7C%20EC2%20%7C%20NAT-FF9900?logo=amazonaws&logoColor=white)
![CI](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white)

## Overview

I wanted a small, realistic template for how a team actually separates environments in AWS: nonprod that's reachable for development and testing, and prod that has no direct path to the internet at all — while still letting the two talk to each other where it's genuinely needed.

- **Nonprod VPC** (`10.1.0.0/16`) — public + private subnets, an Internet Gateway, a NAT Gateway for outbound access from private subnets, a bastion host in the public subnet, and two web servers (running Apache) in the private subnets.
- **Prod VPC** (`10.100.0.0/16`) — private subnets only. No Internet Gateway, no NAT Gateway, no public IPs anywhere. The only way in is through the nonprod bastion, over a VPC peering connection.
- **VPC Peering** — a dedicated module wires the two VPCs together and adds the routes on both sides, so nonprod's bastion can reach prod's private instances without either VPC being exposed to the internet.

The same networking module deploys both environments — it's driven entirely by input variables (CIDR ranges, whether to create public subnets, whether to create a NAT Gateway), so there's one codebase instead of two near-duplicate ones.

## What this demonstrates

- **Modular Terraform design** — three independent, reusable modules (`network`, `security-group`, `vpc-peering`) instead of one monolithic configuration
- **Environment isolation** — nonprod and prod are fully separate Terraform state files, deployed and destroyed independently, with prod having zero public attack surface by design
- **Cross-stack data flow** — environments read each other's outputs via `terraform_remote_state` (e.g. prod's security group looks up the nonprod bastion's security group ID automatically, instead of a value being copy-pasted between configs)
- **Security-group chaining** — access is scoped to *other security groups*, not open CIDR ranges, so SSH only ever comes from the bastion
- **Conditional resource creation** — `count`, dynamic blocks, and `for_each` used to make NAT Gateway, public subnets, and per-instance security groups all optional/parameterized
- **CI validation** — every module and environment is format-checked, `terraform validate`-checked, and scanned with [tfsec](https://github.com/aquasecurity/tfsec) on every push (see `.github/workflows/terraform-ci.yml`)

## Repository structure

```
.
├── modules/
│   ├── network/          # VPC, subnets, IGW, NAT GW, route tables
│   ├── security-group/   # Reusable SG driven by a list of ingress rules
│   └── vpc-peering/      # Peering connection + routes on both sides
├── environments/
│   ├── nonprod/
│   │   ├── network/      # Nonprod VPC (public + private subnets, NAT)
│   │   └── compute/      # Bastion + 2 web servers
│   ├── prod/
│   │   ├── network/      # Prod VPC (private-only, no NAT/IGW)
│   │   └── compute/      # 2 private instances, reachable only via peering
│   └── peering/          # Connects nonprod <-> prod
└── .github/workflows/    # Terraform fmt/validate + tfsec CI
```

Each `environments/*/*` directory is a standalone Terraform root module with its own S3 backend and state file, so you can `plan`/`apply`/`destroy` any layer independently.

## Prerequisites

- An AWS account with credentials configured (`aws sts get-caller-identity` should succeed)
- An S3 bucket to hold Terraform state, with versioning enabled:
  ```bash
  aws s3api create-bucket --bucket <your-bucket-name> --region us-east-1
  aws s3api put-bucket-versioning --bucket <your-bucket-name> --versioning-configuration Status=Enabled
  ```
  Then replace `REPLACE-WITH-YOUR-TFSTATE-BUCKET` in every `backend.tf` file with your bucket name.
- Two SSH key pairs, kept separate on purpose so access to one environment doesn't imply access to the other:
  ```bash
  aws ec2 create-key-pair --key-name nonprod-key --query 'KeyMaterial' --output text > nonprod-key.pem
  chmod 400 nonprod-key.pem
  # repeat for prod-key
  ```
- Terraform >= 1.5 and the AWS CLI installed

## Deploying

Deploy in this order, since later layers read the state of earlier ones:

```bash
# 1. Nonprod network
cd environments/nonprod/network
terraform init && terraform apply

# 2. Prod network
cd ../../prod/network
terraform init && terraform apply

# 3. VPC peering (connects the two)
cd ../../peering
terraform init && terraform apply

# 4. Nonprod compute (bastion + web servers)
cd ../nonprod/compute
cp terraform.tfvars.example terraform.tfvars   # then set your own admin_ip
terraform init && terraform apply

# 5. Prod compute (reads the bastion's SG automatically via remote state)
cd ../../prod/compute
terraform init && terraform apply
```

To tear everything down, `terraform destroy` each directory in reverse order.

## Design decisions

- **One network module, two environments.** Rather than writing separate Terraform for nonprod and prod, `public_subnet_cidrs` and `create_nat_gateway` are just inputs — passing an empty subnet list produces a fully private VPC. This keeps the two environments from drifting apart over time.
- **State split per layer, not per environment.** Network, compute, and peering each get their own state file even within the same environment. It's more files to manage, but it means a change to compute can never accidentally touch the network layer's state.
- **No hardcoded cross-environment references.** Early versions of this had the prod security group's allowed source hardcoded as a literal security-group ID. That's fragile — it breaks silently if the bastion is ever recreated. It now reads the ID from the nonprod compute state via `terraform_remote_state` instead.
- **Security groups reference security groups, not IP ranges**, everywhere it's possible to do so, which is the actual mechanism that keeps prod from being reachable by anything except the specific instance that's supposed to reach it.

## Notes

This was built and tested against an AWS Academy Learner Lab environment, which has some constraints (e.g. a fixed `LabRole` IAM role instead of custom least-privilege roles). In a production AWS account, the next step would be to replace the default IAM permissions with purpose-built roles and add remote-state locking via DynamoDB.
