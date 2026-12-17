#!/bin/bash
# Azure Cloud Shell (Bash) — Resource Inventory Audit & FinOps Tagging
# Module 10: RG-Homelab-India

# 1. List all resources inside the homelab resource group
az resource list --resource-group RG-Homelab-India --output table

# 2. Check VM power states (verify Stopped/deallocated) and IP addresses
az vm list --show-details --output table

# 3. List Network Security Groups in the resource group
az network nsg list --resource-group RG-Homelab-India --output table

# 4. Apply cost-tracking tags to the Resource Group
az group update \
  --name RG-Homelab-India \
  --tags Environment=Homelab Owner=Raja Purpose=Learning

# 5. Verify applied tags
az group show --name RG-Homelab-India --query tags --output table
