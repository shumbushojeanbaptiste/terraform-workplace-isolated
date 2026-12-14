variable "aws_region" {
  description = "AWS region simulated by LocalStack"
  type        = string
  default     = "us-east-1"
}

variable "localstack_endpoint" {
  description = "LocalStack edge endpoint"
  type        = string
  default     = "http://localhost:4566"
}

variable "parking_api_ami" {
  description = "Placeholder AMI ID used by LocalStack"
  type        = string
  default     = "ami-12345678"
}

variable "parking_api_instance_type" {
  description = "Instance type for the parking API EC2 instances"
  type        = string
  default     = "t3.micro"
}
