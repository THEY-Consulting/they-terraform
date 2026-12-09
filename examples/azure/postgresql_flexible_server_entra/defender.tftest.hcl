mock_provider "azurerm" {}
mock_provider "azapi" {}

variables {
  server_name         = "test-postgresql-defender"
  resource_group_name = "test-rg"
  location            = "North Europe"
  admin_password      = "Example-Password123!"
}

run "omitting_defender_leaves_the_setting_unmanaged" {
  command = plan

  module {
    source = "../../../azure/database/postgresql-flexible"
  }

  assert {
    condition     = length(azapi_update_resource.defender) == 0
    error_message = "Omitting defender_enabled must leave the server's Defender setting unmanaged."
  }
}

run "enable_defender" {
  command = plan

  module {
    source = "../../../azure/database/postgresql-flexible"
  }

  variables {
    defender_enabled = true
  }

  assert {
    condition = (
      azapi_update_resource.defender[0].name == "Default" &&
      azapi_update_resource.defender[0].type == "Microsoft.DBforPostgreSQL/flexibleServers/advancedThreatProtectionSettings@2025-08-01" &&
      azapi_update_resource.defender[0].body.properties.state == "Enabled"
    )
    error_message = "Enabling Defender must set the server's Default advanced threat protection setting to Enabled."
  }
}

run "disable_defender" {
  command = plan

  module {
    source = "../../../azure/database/postgresql-flexible"
  }

  variables {
    defender_enabled = false
  }

  assert {
    condition     = azapi_update_resource.defender[0].body.properties.state == "Disabled"
    error_message = "Disabling Defender must explicitly write Disabled."
  }
}
