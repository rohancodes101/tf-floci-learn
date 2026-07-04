#!/usr/bin/env bash

set -e

echo "========================================"
echo " Floci + Terraform Setup"
echo "========================================"

########################################
# Step 1 - Check Docker
########################################

echo ""
echo "[1/8] Checking Docker..."

if ! command -v docker >/dev/null 2>&1; then
    echo "Docker is not installed."
    exit 1
fi

docker --version
docker ps

########################################
# Step 2 - Start Floci
########################################

echo ""
echo "[2/8] Starting Floci..."

if docker ps --format '{{.Names}}' | grep -q "^floci$"; then
    echo "Floci is already running."
else

    docker rm -f floci >/dev/null 2>&1 || true

    docker run -d \
        --name floci \
        -p 4566:4566 \
        -v /var/run/docker.sock:/var/run/docker.sock \
        floci/floci:latest

    echo "Waiting for Floci..."
    sleep 10
fi

docker ps

########################################
# Step 3 - Install Terraform
########################################

echo ""
echo "[3/8] Checking Terraform..."

if ! command -v terraform >/dev/null 2>&1; then

    echo "Installing Terraform..."

    sudo apt update

    sudo apt install -y \
        gnupg \
        software-properties-common \
        curl

    curl -fsSL https://apt.releases.hashicorp.com/gpg \
        | sudo gpg --dearmor \
        -o /usr/share/keyrings/hashicorp.gpg

    echo "deb [signed-by=/usr/share/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" \
        | sudo tee /etc/apt/sources.list.d/hashicorp.list

    sudo apt update
    sudo apt install -y terraform
fi

terraform version

########################################
# Step 4 - Install AWS CLI
########################################

echo ""
echo "[4/8] Checking AWS CLI..."

if ! command -v aws >/dev/null 2>&1; then

    echo "Installing AWS CLI..."

    sudo apt update
    sudo apt install -y awscli
fi

aws --version

########################################
# Step 5 - Fake Credentials
########################################

echo ""
echo "[5/8] Exporting fake AWS credentials..."

export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1

########################################
# Step 6 - Create Terraform Project
########################################

echo ""
echo "[6/8] Creating project..."

mkdir -p terraform-floci-lab

cd terraform-floci-lab

cat > main.tf <<EOF
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {

  region = "us-east-1"

  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_metadata_api_check = true
  skip_requesting_account_id = true

  endpoints {

    s3 = "http://localhost:4566"

  }
}

resource "aws_s3_bucket" "demo" {

  bucket = "rohan-demo-bucket"

}
EOF

########################################
# Step 7 - Terraform
########################################

echo ""
echo "[7/8] Running Terraform..."

terraform init

terraform plan

terraform apply -auto-approve

########################################
# Step 8 - Verify
########################################

echo ""
echo "[8/8] Verifying bucket..."

aws \
--endpoint-url=http://localhost:4566 \
s3 ls

echo ""
echo "========================================"
echo "SUCCESS!"
echo "Bucket created successfully."
echo "========================================"

read -p "Destroy resources now? (y/N): " answer

if [[ "$answer" =~ ^[Yy]$ ]]; then
    terraform destroy -auto-approve
fi

echo ""
echo "Done."