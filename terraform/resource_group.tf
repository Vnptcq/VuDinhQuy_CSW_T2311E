# Resource Group
resource "azurerm_resource_group" "main" {
  name     = "quyvd6-devops-intern"
  location = "southeastasia"
  tags     = local.common_tags
}

