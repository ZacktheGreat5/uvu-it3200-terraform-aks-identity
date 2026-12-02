variable "subscription_id" {
  type        = string
  description = "Azure subscription ID"
}

variable "student_name" {
  type        = string
  description = "Lowercase letters and digits only (used in the ACR name)"
}

variable "location" {
  type    = string
  default = "westus2"
}

variable "node_vm_size" {
  type    = string
  default = "Standard_B2s"
}

variable "node_count" {
  type    = number
  default = 1
}

variable "app_namespace" {
  type    = string
  default = "demo-app"
}

variable "enable_sp_aks_roles" {
  type        = bool
  default     = false
  description = "Assign the service principal its AKS roles (false for the Part 4 failure test, true for Part 5)"
}

variable "user_object_id" {
  type        = string
  default     = ""
  description = "Object ID of the personal Entra account used for Part 6 troubleshooting"
}

variable "enable_user_admin" {
  type        = bool
  default     = false
  description = "TEMPORARY: grant the personal user Cluster Admin to create the namespace"
}