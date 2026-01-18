variable "vpc_1_cider" {
  description = "VPC CIDR block"
  type        = string
}

variable "pub_sub_cider" {
  description = "Public subnet CIDR block"
  type        = string
}

variable "pri_sub_cider" {
  description = "Private subnet CIDR block"
  type        = string
}

variable "environment" {
  description = "Environment name (prod or non-prod)"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "instance_count" {
  description = "Number of instances to create"
  type        = number
}

variable "ingress_rules" {
  description = "List of ingress port configurations"
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
    description = string
  }))
}