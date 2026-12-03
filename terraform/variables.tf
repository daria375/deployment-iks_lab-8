variable "admin_cidr" {
  description = "Public IP address allowed to connect through SSH"
  type        = string
}

variable "public_key_path" {
  description = "Path to the SSH public key file"
  type        = string
}