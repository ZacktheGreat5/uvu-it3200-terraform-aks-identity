# Part 3: the kubelet identity pulls images from ACR
resource "azurerm_role_assignment" "kubelet_acr_pull" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}

# Part 5: service principal roles (disabled until the Part 4 failure test is done)
resource "azurerm_role_assignment" "sp_cluster_user" {
  count                = var.enable_sp_aks_roles ? 1 : 0
  scope                = azurerm_kubernetes_cluster.aks.id
  role_definition_name = "Azure Kubernetes Service Cluster User Role"
  principal_id         = azuread_service_principal.sp.object_id
}

resource "azurerm_role_assignment" "sp_rbac_writer_ns" {
  count                = var.enable_sp_aks_roles ? 1 : 0
  scope                = "${azurerm_kubernetes_cluster.aks.id}/namespaces/${var.app_namespace}"
  role_definition_name = "Azure Kubernetes Service RBAC Writer"
  principal_id         = azuread_service_principal.sp.object_id
}

resource "azurerm_role_assignment" "sp_rbac_reader_cluster" {
  count                = var.enable_sp_aks_roles ? 1 : 0
  scope                = azurerm_kubernetes_cluster.aks.id
  role_definition_name = "Azure Kubernetes Service RBAC Reader"
  principal_id         = azuread_service_principal.sp.object_id
}

resource "azurerm_role_assignment" "user_cluster_admin" {
  count                = var.enable_user_admin ? 1 : 0
  scope                = azurerm_kubernetes_cluster.aks.id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = var.user_object_id
}