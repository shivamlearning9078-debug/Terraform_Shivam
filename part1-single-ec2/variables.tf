
variable "aws_region" {
  description = "AWS deployment region"
  default     = "ap-southeast-2"
}

variable "instance_type" {
  description = "EC2 instance size"
  default     = "t3.micro"
}

variable "project_name" {
  description = "Project name"
  default     = "Terraform-Shivam"
}
