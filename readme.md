# Terraform + Flocci on GitHub Codespaces

This project demonstrates how to learn Terraform using Flocci inside GitHub Codespaces without an AWS account.

## Prerequisites

- GitHub account
- GitHub Codespaces
- Docker available in the Codespace

## Start Flocci

```bash
docker run -d \
  --name flocci \
  -p 4566:4566 \
  floci-io/floci
```

Verify:

```bash
docker ps
```

## Install Terraform (if needed)

```bash
terraform version
```

If Terraform is not installed, install it using the official HashiCorp repository.

## Terraform Commands

Initialize:

```bash
terraform init
```

Preview changes:

```bash
terraform plan
```

Apply:

```bash
terraform apply
```

Destroy resources:

```bash
terraform destroy
```

## Project Structure

```
.
├── main.tf
└── README.md
```

## Learning Goals

- Terraform basics
- AWS Provider configuration
- Resource creation
- Terraform state
- Variables
- Outputs
- Modules

All AWS resources are created inside Flocci, not in a real AWS account.
