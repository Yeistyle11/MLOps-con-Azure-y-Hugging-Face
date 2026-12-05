variable "github_owner" { type = string }
variable "github_repo" { type = string }
variable "app_name" { type = string }
variable "resource_group_id" { type = string }

variable "branch" {
  type    = string
  default = "main"
}

variable "role_name" {
  type    = string
  default = "Contributor"
}

variable "github_owner_id" { type = string }
variable "github_repo_id" { type = string }
