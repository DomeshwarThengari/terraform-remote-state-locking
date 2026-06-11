# AWS Terraform Remote State & State Locking

This repository contains a Terraform configuration demonstrating how to set up secure, collaborative remote state management on AWS using an **S3 Bucket** for state storage and a **DynamoDB Table** for state locking.

State locking prevents concurrent runs of `terraform apply` from modifying the state file at the same time, protecting your infrastructure from corruption.

---

## 🏗️ Project Architecture & Workflow

The project is structured into two separate workspaces to avoid circular dependencies:

```mermaid
graph TD
    subgraph Bootstrapping Remote Backend [Phase 1: Remote-infra]
        S3[AWS S3 Bucket]
        DDB[AWS DynamoDB Table]
    end

    subgraph Deploying Application [Phase 2: Root Workspace]
        EC2[4x EC2 Instances]
        SG[VPC Security Group]
        KP[SSH Key Pair]
        State[terraform.tfstate]
    end

    S3 -->|Stores State File| State
    DDB -->|Provides State Lock| State
```

1. **Phase 1 (`Remote-infra/`)**: Provisions the backend resources (S3 bucket and DynamoDB table) using local state.
2. **Phase 2 (Root Workspace)**: Configures the S3 backend, references the resources created in Phase 1, and deploys the EC2 instances, security groups, and key pairs.

---

## 📂 Project Structure

```text
├── Remote-infra/
│   ├── dynamodb.tf       # Defines the DynamoDB lock table
│   ├── providers.tf      # AWS Provider configuration
│   ├── s3.tf             # Defines the S3 bucket for remote state
│   ├── terraform.tf      # Provider requirements
│   └── outputs.tf        # Outputs for S3 bucket name and DynamoDB table name
├── Ec2.tf                # Defines EC2 instances, Security Group, and SSH Key Pair
├── variables.tf          # Input variables for region, AMI, instance type, and environment
├── outputs.tf            # Outputs for EC2 instance ARNs and Public IPs
├── provider.tf           # AWS Provider configuration for root workspace
├── terraform.tf          # S3 Backend configuration linking to Remote-infra
├── terra-automate-key    # Generated SSH private key (do not commit to VCS)
└── terra-automate-key.pub# Generated SSH public key
```

---

## 🛠️ Setup & Deployment Guide

### Prerequisites
* [Terraform](https://developer.hashicorp.com/terraform/downloads) installed (v1.15.x recommended).
* AWS CLI installed and configured with appropriate credentials.

---

### Step 1: Provision the Remote Backend
Navigate to the `Remote-infra` directory to create the S3 bucket and DynamoDB table:

```bash
cd Remote-infra
terraform init
terraform apply -auto-approve
```

Once completed, it will output the S3 bucket and DynamoDB table names:
* **S3 Bucket Name**: `my-test-bucket-for-remote-infra`
* **DynamoDB Table Name**: `remote-infra-table`

---

### Step 2: Configure and Deploy the Application Infrastructure
1. Navigate back to the root directory:
   ```bash
   cd ..
   ```

2. Generate the SSH key pair required by `Ec2.tf`:
   ```bash
   ssh-keygen -t rsa -b 2048 -f terra-automate-key -N ""
   ```

3. Initialize and configure the backend (Terraform will automatically configure state locking and remote storage using the backend block in `terraform.tf`):
   ```bash
   terraform init
   ```

4. Apply the configuration to launch 4 EC2 instances:
   ```bash
   terraform apply -auto-approve
   ```

---

## ⚙️ Configuration Details

### Root Variables (`variables.tf`)

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `aws_region` | AWS region where resources will be provisioned | `string` | `"us-east-1"` |
| `ami_id` | AMI ID for the EC2 instances | `string` | `"ami-091138d0f0d41ff90"` |
| `instance_type` | Instance type for the EC2 instances | `string` | `"t3.micro"` |
| `my_environment` | Deployment environment (dev, staging, prd) | `string` | `"dev"` |

### Root Outputs (`outputs.tf`)

| Name | Description |
|------|-------------|
| `ec2_arn` | List of ARNs of the provisioned EC2 instances |
| `ec2_public_ip` | List of Public IP addresses of the provisioned EC2 instances |

---

## 🧹 Cleanup & Teardown

To tear down the infrastructure, always destroy the root workspace application resources first, followed by the backend infrastructure.

1. **Destroy root resources**:
   ```bash
   terraform destroy -auto-approve
   ```

2. **Destroy backend infrastructure**:
   ```bash
   cd Remote-infra
   terraform destroy -auto-approve
   ```
