variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.medium"
}

variable "key_name" {
  description = "Name of your existing EC2 key pair"
  type        = string
  default     = "ekad-exam"
}

variable "is_baking" {
 description = "If to baking a ami"
 default = true
 type = bool
}