
variable "aws_region" {
  type = string
}

variable "project_name" {
  type = string
}

variable "key_pair_name" {
  type = string
}

variable "vpn_cidr" {
  type = string
}

variable "subnet1_cidr" {
  type = string
}

variable "subnet2_cidr" {
  type = string
}


variable "subnet1_az" {
  type = string
}

variable "subnet2_az" {
  type = string
}

variable "s3_bucket_name" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "webserver1_Name" {
  type = string
}

variable "webserver2_Name" {
  type = string
}
variable "webserver1_userdata_file" {
  type = string
}

variable "webserver2_userdata_file" {
  type = string
}
