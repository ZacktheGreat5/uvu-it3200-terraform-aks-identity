resource "azuread_application" "app" {
  display_name = "sp-uvu-it3200-${var.student_name}-aks"
}

resource "azuread_service_principal" "sp" {
  client_id = azuread_application.app.client_id
}

# Temporary lab secret. It is stored in Terraform state, so never commit state.
resource "azuread_service_principal_password" "sp_secret" {
  service_principal_id = azuread_service_principal.sp.id
  end_date_relative    = "168h"
}