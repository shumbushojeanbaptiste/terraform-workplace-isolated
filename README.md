# Application API Infrastructure (Terraform)

This repository is a learning project for building reusable, environment-separated
infrastructure for a Application API. The target is to run the application in
development, staging, and production on real AWS. For now, AWS resources are
simulated locally with LocalStack to avoid creating or paying for real AWS
resources while developing.

## Current status

The current configuration:

- Generates development, staging, and production application configuration files
  with the `modules/app-config` module.
- Creates one VPC and subnet, then requests three EC2 instances in that subnet.
- Targets LocalStack's EC2 and S3 endpoints using placeholder credentials and a
  placeholder AMI ID.
- Configures an S3 backend with state locking. The backend bucket must be
  created in LocalStack before Terraform can initialize.

This is an early learning setup, not a production deployment. The three
environments currently have generated config files and tags/locals, but they do
not yet have separate infrastructure or separate state. The EC2 configuration
does not yet build, upload, or start the Application API application. The
`ami-12345678` value is only a LocalStack placeholder and is not a real AWS AMI.
The AWS provider is currently configured for LocalStack; do not use this
configuration to create real AWS resources.

## Prerequisites

- Terraform CLI
- Docker
- LocalStack running on `http://localhost:4566`, with the EC2 and S3 services
  enabled

Start LocalStack in a terminal:

```powershell
docker run --rm -it --name localstack -p 4566:4566 -e SERVICES=ec2,s3 -e AWS_DEFAULT_REGION=us-east-1 localstack/localstack
```

Keep that terminal open while using Terraform. Depending on the LocalStack
version and EC2 features being exercised, LocalStack may also need access to the
Docker socket.

## Initialize the LocalStack backend

Terraform's S3 backend does not create its own bucket. In a second terminal,
run the bootstrap script to create the backend bucket in LocalStack if it does
not already exist:

```powershell
.\scripts\bootstrap-localstack.ps1
```

The script defaults to a LocalStack container named `localstack` and uses the
bucket name configured in `backend.tf`. If your container has a different name,
pass it with `-ContainerName`, for example:

```powershell
.\scripts\bootstrap-localstack.ps1 -ContainerName localstack-aws-lab
```

If this directory already has local Terraform state, migrate it to the new
LocalStack backend:

```powershell
terraform init -migrate-state
```

For a fresh checkout with no local state to migrate, use `terraform init`.

LocalStack's data may be temporary depending on its persistence configuration.
Do not treat this local backend as a durable or team-ready state store.

## Work with Terraform workspaces

Workspaces keep separate Terraform state for each environment. Initialize the
LocalStack backend first, then create each named workspace once:

```powershell
terraform workspace new development
terraform workspace new staging
terraform workspace new production
```

Select an existing workspace and confirm which one is active:

```powershell
terraform workspace select staging
terraform workspace show
terraform workspace list
```

The `default` workspace is created automatically. Use `terraform workspace new`
the first time you create an environment; use `terraform workspace select` to
switch to it later.

Inspect the active workspace and its environment settings with the Terraform
console. For example, when `staging` is selected:

```text
PS> terraform workspace show
staging

PS> terraform console
> terraform.workspace
"staging"
> local.current_environment
{
  "environment" = "staging"
  "instance_count" = 2
  "instance_type" = "t3.micro"
}
> exit
```

The current environment settings are defined in `environment.tf`. The named
workspaces have these values:

| Workspace | `instance_count` | `instance_type` |
| --- | ---: | --- |
| `default` | 3 | `t3.micro` |
| `development` | 1 | `t3.micro` |
| `staging` | 2 | `t3.micro` |
| `production` | 3 | `t3.micro` |

You can inspect the output values for the active workspace with:

```powershell
terraform output
terraform output current_environment
terraform output planned_instance_count
terraform output planned_instance_type
```

Important: workspace state is isolated, but the current EC2 resource and app
configuration module do not yet use `local.current_environment` to select their
settings. They still use the static resource/module configuration described
above. Treat the workspace values as examples until the resources are wired to
those values. Workspaces alone are not a complete security or environment
boundary.
With the S3 backend, non-default workspace states are stored under the
backend's workspace prefix (Terraform's default is `env:`) and workspace name;
they are not stored at the default workspace's state object key.

## Plan and apply

From the repository root, with LocalStack still running:

```powershell
terraform fmt -check
terraform validate
terraform plan
```

To create the simulated resources in LocalStack:

```powershell
terraform apply
```

To remove resources created in LocalStack:

```powershell
terraform destroy
```

Other useful commands for day-to-day project management:

```powershell
# Format all Terraform files, including child modules
terraform fmt -recursive

# Check configuration and provider/module dependencies
terraform validate
terraform providers

# Review managed resources and a specific resource's state
terraform state list
terraform state show 'aws_instance.Application_api[0]'

# Reconfigure the backend after changing backend settings
terraform init -reconfigure
```

Use `terraform init -migrate-state` when intentionally moving existing state to
a new backend. Use `terraform init -reconfigure` only when you want Terraform to
stop using the previously initialized backend configuration; it does not copy
state. Always select and verify the intended workspace before running `plan`,
`apply`, or `destroy`.

The AWS provider endpoint and placeholder credentials are configured in
`versions.tf`. The S3 backend endpoint and bucket are configured separately in
`backend.tf`. Keep state files and any real credentials out of source control.

## Target architecture

The intended end state is reusable Terraform modules with independent
development, staging, and production configurations. Environment-specific
settings should be kept separate from shared infrastructure logic, so an
environment can be planned and applied without unintentionally changing the
others.

For the application, the deployment workflow should build a versioned container
image, publish it to Amazon ECR, and run it on AWS (for example, with ECS
Fargate). LocalStack can be used to develop and test supported AWS API
interactions locally. A real AWS deployment must use real AWS resources and
credentials and should be validated separately; the LocalStack placeholder AMI
and endpoint must not be used for it.

## Learning goals and roadmap

| Goal | Intended outcome | Status |
| --- | --- | --- |
| 1. Advanced modules | Reusable modules for networking, compute, and application deployment, with clear inputs and outputs. | In progress: an `app-config` module exists; AWS infrastructure is still in the root module. |
| 2. Data sources and expressions | Use data sources, `for_each`, `count`, `lookup`, `try`, and other expressions to build infrastructure dynamically. | In progress: environment maps, expressions, and a local-file data source are present; an AWS AMI lookup is deferred because the current target is LocalStack. |
| 3. Remote state and locking | Store state remotely with access controls and locking for safe team collaboration. | LocalStack S3 backend and lockfile are configured for practice; the bucket must be bootstrapped and this is not durable/team-ready state. |
| 4. Dev/staging/prod architecture | Isolate environment configuration and state, and make promotion between environments deliberate. | Partial: config files and tags exist for three environments; their AWS resources and state are not separated yet. |
| 5. Secrets and security | Avoid hardcoded secrets, apply least privilege, protect state, and use secure secret storage such as AWS Secrets Manager or Systems Manager Parameter Store. | Not implemented for real AWS. LocalStack's `test` credentials are intentionally non-secret placeholders. |
| 6. Import and lifecycle | Safely bring existing resources under Terraform management and use lifecycle rules only where they are needed. | Not implemented. Practice imports against disposable LocalStack resources first. |
| 7. CI/CD with GitHub Actions | Add formatting, validation, and plan checks, then controlled applies with environment approvals and short-lived AWS credentials via GitHub OIDC. | Not implemented. |

## Moving from LocalStack to AWS

Treat this as a deliberate deployment change, not just a credentials swap:

1. Configure the AWS provider for the target AWS account and region, and remove
   LocalStack endpoints, placeholder credentials, and the placeholder AMI.
2. Select a valid AMI or implement the planned ECR-to-ECS application workflow.
3. Configure real AWS authentication outside the Terraform files, preferably
   through an AWS profile for local work and GitHub OIDC for CI.
4. Configure a durable AWS S3 state bucket and locking before collaborating or
   applying to a shared AWS environment. The LocalStack backend endpoint and
   bucket in `backend.tf` must be replaced with the AWS backend configuration.
5. Review `terraform plan` carefully and confirm the selected account,
   environment, and state before applying.

Never point a real AWS provider at a LocalStack state file (or vice versa)
without first deciding how state should be handled. Keep separate state for
LocalStack experiments and each real environment.