# Azure Cloud Infrastructure & Identity Homelab

**Raja Sonkar** | Technical Support Engineer

> **Verification & Cost-Control Note:** Live portal screenshots of persistent resources are embedded inline below. Ephemeral lab resources (`vmss-homelab-web01`, `lb-homelab-web01`, `aci-raja-demo`, `rajacloud.internal`, `Disk-Data-01`, and `Snap-Disk-Data-01`) were verified and intentionally deleted afterward to preserve Azure Free Trial credits.

I built this hands-on Azure environment to move beyond theory and operate core cloud infrastructure, networking, storage, PaaS services, identity governance, and real-world troubleshooting under strict free-trial budget controls. All resources were deployed, tested for failure conditions, audited via CLI/logs, and cleaned up or deallocated to prevent unnecessary charges.

This repository documents a personal homelab and test environment running on an Azure Free Trial (`Azure subscription 1`) integrated with Microsoft Entra ID Free (`rajasonkar0304gmail.onmicrosoft.com`). It complements my separate **[Hybrid-EntraID-Intune-Lab](https://github.com/)** repository focused on on-premises Active Directory, Entra Connect, Intune MDM, Conditional Access, LAPS, and BitLocker.

---

## Architecture Overview

```mermaid
flowchart TB
    Admin["Cloud Admin\n(cloudadmin@rajasonkar0304gmail.onmicrosoft.com\nGlobal Admin + Subscription Owner)"]
    Entra["Microsoft Entra ID (Free)\nUsers • Security Groups • B2B Guests\nSign-in Logs (50126) • Security Defaults"]

    subgraph RG["Resource Group: RG-Homelab-India (Tagged: Environment, Owner, Purpose)"]
        subgraph Hub["VNet-Homelab-01 (10.10.0.0/16) — Central India"]
            S1["Subnet-Servers\n(10.10.1.0/24)"]
            S2["Subnet-Clients\n(10.10.2.0/24)"]
            SA["Subnet-App\n(NSG-App-Subnet • Service Endpoint)"]
        end

        Spoke["VNet-Spoke-02\n(10.50.0.0/16)\nResource Locks Tested"]
        DNS["Private DNS Zone\nrajacloud.internal\n(Auto-registration + A record)"]
        UDR["Route Table\nRT-Homelab-Custom\n(UDR → 10.0.1.4)"]

        subgraph Compute["Compute & Scaling (East US 2)"]
            VM["AZ-WIN-SRV01\nWindows Server 2022 + IIS\nASG-Web • Standard HDD Snapshot"]
            LB["lb-homelab-web01\nPublic Load Balancer (TCP/80)"]
            VMSS["vmss-homelab-web01\nUbuntu 22.04 • nginx cloud-init\nAutoscaling (Microsoft.Insights)"]
        end

        subgraph StorageSec["Storage, Secrets & PaaS"]
            ST["sthomelabraja01 (Standard LRS)\nAzure Files (Z:) • Blob (SAS) • $web\nLifecycle Policy • Storage Firewall"]
            KV["kv-homelab-raja01\nStandard Tier • Data-Plane RBAC\nSecret Versioning"]
            APP["app-homelab-raja01\nApp Service (Free F1) • Kudu\nSystem-Assigned Managed Identity"]
            SQL["sql-homelab-raja01 / db-homelab-app01\nAzure SQL Database (Free Offer)\nIP Firewall Allowlist"]
            ACI["aci-raja-demo\nAzure Container Instances\n(HTTP/80 • Ephemeral)"]
            LA["la-homelab-auto01\nLogic Apps (Consumption)\nHTTP GET → Response"]
        end
    end

    Admin --> Entra
    Admin --> RG
    Entra -. "RBAC (Reader / Secrets Officer / Secrets User)" .-> RG
    Hub <--> |"Two-Way VNet Peering"| Spoke
    DNS -. "Virtual Network Link" .-> Hub
    UDR -. "Tested on Subnet-App" .-> SA
    LB --> VMSS
    SA --> |"Microsoft.Storage Service Endpoint"| ST
    APP --> |"Key Vault Secrets User"| KV
```

### Live Environment Topology (Azure Resource Visualizer)

![Resource Visualizer Architecture Map](./screenshots/02-Resource-Visualizer.png)

---

## Lab Environment & Key Resources

| Component | Name / Value | Details |
| :--- | :--- | :--- |
| **Subscription** | `Azure subscription 1` | Azure Free Trial (`$200` / 30-day credit) |
| **Entra ID Tenant** | `rajasonkar0304gmail.onmicrosoft.com` | Microsoft Entra ID Free |
| **Primary Admin** | `cloudadmin@rajasonkar0304gmail.onmicrosoft.com` | Global Administrator + Subscription `Owner` |
| **Resource Group** | `RG-Homelab-India` | Central India; tagged `Environment=Homelab`, `Owner=Raja`, `Purpose=Learning` |
| **Hub VNet** | `VNet-Homelab-01` (`10.10.0.0/16`) | `Subnet-Servers` (`10.10.1.0/24`), `Subnet-Clients` (`10.10.2.0/24`) — non-overlapping with on-prem `192.168.x.x` |
| **Spoke VNet** | `VNet-Spoke-02` (`10.50.0.0/16`) | Two-way peered with `VNet-Homelab-01` |
| **Windows IaaS VM** | `AZ-WIN-SRV01` | Windows Server 2022 Datacenter: Azure Edition `[smalldisk]` Hotpatch x64, `Standard_F1als_v7` (East US 2), Standard SSD OS disk |
| **Storage Account** | `sthomelabraja01` | Standard LRS (Azure Files, Blob Containers, `$web` Static Website, Lifecycle Rules, Firewall) |
| **Key Vault** | `kv-homelab-raja01` | Standard tier, Azure RBAC mode, 7-day soft-delete, purge protection disabled |
| **PaaS Web App** | `app-homelab-raja01` | Windows, `.NET 8 (LTS)`, Free `F1` tier, System-Assigned Managed Identity |
| **Managed Database** | `sql-homelab-raja01` / `db-homelab-app01` | Azure SQL Database Free Offer, SQL Authentication, Locally-redundant backup |
| **Scaling & HA** | `vmss-homelab-web01` + `lb-homelab-web01` | Ubuntu 22.04 LTS Scale Set (Uniform, Autoscaling), `nginx` via `Custom data`, Public Load Balancer (`TCP/80`) |
| **Containers & Automation** | `aci-raja-demo` / `la-homelab-auto01` | ACI Linux Quickstart (`raja-aci-demo01`) & Logic App (Consumption plan) |
| **Private DNS** | `rajacloud.internal` | Linked to `VNet-Homelab-01` with auto-registration (removed after test) |

---

## Technologies & Services Used

- **Compute & Containers:** Azure Virtual Machines, VM Scale Sets (VMSS), Azure Container Instances (ACI), Run Command, Boot/Password Reset VM Agent
- **Networking:** VNets, Subnets, VNet Peering, NSGs, ASGs, Route Tables (UDR), Azure Load Balancer, Private DNS Zones, Service Endpoints, Network Watcher Topology
- **Storage & Recovery:** Azure Files (SMB), Blob Storage, SAS Tokens, Lifecycle Management, Static Websites (`$web`), Managed Data Disks, Incremental & OS Disk Snapshots
- **PaaS & Serverless:** Azure SQL Database, Azure App Service (Kudu Console), Azure Logic Apps (Consumption)
- **Identity, Security & Governance:** Microsoft Entra ID (Free), Azure RBAC (Management & Data Plane), Managed Identities, Azure Key Vault, B2B Guest Collaboration, Security Defaults, Sign-in Logs, Azure Policy, Resource Locks
- **Automation, Monitoring & FinOps:** Azure Cloud Shell (Bash), Azure CLI (`az`), ARM Templates (JSON), Resource Tagging, Activity Log, Platform Metrics, Azure Advisor, Service Health

---

## Completed Modules & Hands-On Tickets (27 Labs)

### 1. Core Compute, Networking & Routing
- **Subscription & Admin Architecture:** Activated Azure Free Trial, created native cloud admin `cloudadmin`, and delegated `Owner` RBAC on `Azure subscription 1`.
- **Mod 1 — Resource Groups & VNets:** Built `RG-Homelab-India` and `VNet-Homelab-01` (`10.10.0.0/16`) segmented into `Subnet-Servers` (`10.10.1.0/24`) and `Subnet-Clients` (`10.10.2.0/24`), accounting for Azure's 5 reserved IPs per subnet (`.0`, `.1`, `.2`, `.3`, `.255`).

  ![Resource Group Overview and FinOps Tags](./screenshots/01-RG-Overview-Tags.png)

- **Mod 2 — Windows Server VM & NSG:** Deployed `AZ-WIN-SRV01` (RDP `3389` enabled, `Delete public IP and NIC when VM is deleted` checked), connected via RDP, and added custom inbound rule `Allow-HTTP-80` (`TCP/80`, Priority `310`).
- **Mod 5 — IIS Web Server & NSG Priority Test:** Installed IIS (`Install-WindowsFeature -Name Web-Server -IncludeManagementTools`), verified external HTTP load, then added Deny rule `Block-HTTP-Test` at Priority `300` to prove lower priority numbers override higher Allow rules; cleaned up the Deny rule after testing.
- **Mod 8 — Static Private IP & Subnet-Level NSG:** Converted `AZ-WIN-SRV01`'s NIC private IP from Dynamic to Static, created `Subnet-App`, associated `NSG-App-Subnet`, and mapped dependencies using **Resource Visualizer**.

  ![AZ-WIN-SRV01 Networking and NSG Rules](./screenshots/05-VM-Networking-NSG.png)

- **Mod 13 — Two-Way VNet Peering:** Created non-overlapping `VNet-Spoke-02` (`10.50.0.0/16`) and established bidirectional peering (`Homelab01-to-Spoke02` / `Spoke02-to-Homelab01`), verifying `Connected` status and non-transitive routing behavior.

  ![VNet Subnets and Two-Way Peering](./screenshots/04-VNet-Subnets-Peering.png)

- **Mod 18 — ASGs & Custom Route Tables (UDR):** Built `ASG-Web` (attached to `AZ-WIN-SRV01` NIC) and `ASG-App`, configured role-based rule `Allow-Web-To-App-SQL` (`TCP/1433`, Priority `100`), created `RT-Homelab-Custom` routing `10.50.0.0/16` to simulated NVA `10.0.1.4`, viewed Network Watcher **Topology**, and disassociated the test route afterward.

  ![Subnet NSG, ASGs, and Route Table](./screenshots/06-NSG-ASG-RouteTable.png)

- **Ticket #19 — Private DNS Zones:** Deployed `rajacloud.internal`, linked `VNet-Homelab-01` (`link-homelab-01`) with auto-registration enabled, added `A` record `app` → `10.0.1.4`, and verified that peered VNets require their own explicit DNS link. Cleaned up afterward.
- **Ticket #20 — Emergency VM Rescue (Password Reset):** Reset the local administrator password directly via Azure Portal's VM Agent during an RDP lockout scenario.

### 2. Storage, Disk Management & Recovery
- **Mod 3 — Azure Storage & Cloud File Shares:** Provisioned `sthomelabraja01` (Standard LRS), created SMB share `company-data` (adjusted quota from default `100 TiB` to `5 GiB`), and mounted it as `Z:` on `AZ-WIN-SRV01` via PowerShell / `CMDKEY`. Verified live file sync (`homelab-test.txt`) in the portal.
- **Mod 6 — Blob Storage & Temporary SAS Tokens:** Created private container `lab-docs`, verified anonymous URL access returned an XML authorization error, generated a 15-minute Read-Only SAS URL, and verified access in InPrivate mode without sharing storage keys.
- **Mod 9 — Managed Data Disks & Incremental Snapshots:** Attached `Disk-Data-01` (`4 GiB` Standard HDD LRS), initialized as GPT/NTFS (`AppData F:`), captured incremental snapshot `Snap-Disk-Data-01`, and performed full detach + delete cleanup to avoid orphaned disk billing.
- **OS Disk Point-in-Time Snapshot Strategy:** Captured a `Standard HDD` OS disk snapshot of `AZ-WIN-SRV01` while deallocated before risky patching, documenting the full recovery sequence (create managed disk from snapshot → swap OS disk on VM).
- **Mod 15 — Lifecycle Rules, `$web` Static Site & Storage Firewall:**
  - Configured `Auto-Delete-Old-Logs` lifecycle rule (delete blobs under `lab-docs/logs/` older than 30 days).
  - Enabled serverless `$web` static website hosting (`index.html`).
  - Restricted public network access using a free `Microsoft.Storage` Service Endpoint on `Subnet-App`, verified `403 AuthorizationFailure`, whitelisted client IP to restore access, then reset public access cleanly for lab portability.

  ![Storage Account Shares, Containers, and Lifecycle](./screenshots/07-Storage-Shares-Blobs.png)

### 3. PaaS, Containers, Serverless & High Availability
- **Mod 11 — Azure Key Vault & Data-Plane RBAC:** Created `kv-homelab-raja01` (Standard tier, RBAC model), hit the intentional Owner data-plane lockout, assigned `Key Vault Secrets Officer`, and tested secret versioning & expiration on `App-DB-Password` (`v1 → v2`, secret values omitted here for security).

  ![Azure Key Vault and Data-Plane RBAC](./screenshots/08-KeyVault-RBAC.png)

- **Mod 12 — Azure App Service & Managed Identity:** Deployed `app-homelab-raja01` on Free `F1` tier (Application Insights off), updated `hostingstart.html` via Kudu Console (`Debug console → CMD`), enabled System-Assigned Managed Identity, and granted `Key Vault Secrets User` on `kv-homelab-raja01` for passwordless secret access.

  ![App Service F1 and Managed Identity](./screenshots/09-AppService-Identity.png)

- **Ticket #21 — Azure Container Instances (ACI):** Deployed `aci-raja-demo` (`aci-helloworld` Linux image, DNS label `raja-aci-demo01`, `TCP/80`), verified container HTTP logs, and deleted the instance immediately to stop per-second billing.
- **Ticket #22 — Azure Logic Apps (Consumption):** Built a no-code HTTP `GET` Request trigger → HTTP Response workflow (`la-homelab-auto01`), verified live browser response and `Succeeded` status in **Runs history**, then disabled/deleted it.

  ![Logic App Consumption Runs History](./screenshots/11-LogicApp-History.png)

- **Ticket #26 — Azure SQL Database (PaaS / RDS Equivalent):** Provisioned Free-tier `sql-homelab-raja01` / `db-homelab-app01` (SQL Auth `sqladmin`, locally-redundant backup), added client IP to SQL firewall rules, and executed DDL/DML queries via Query Editor:
  ```sql
  CREATE TABLE Tickets (Id INT PRIMARY KEY, Title VARCHAR(50));
  INSERT INTO Tickets VALUES (26, 'Azure SQL RDS Test');
  SELECT * FROM Tickets;
  ```

  ![Azure SQL Database Free Tier](./screenshots/10-Azure-SQL.png)

- **Ticket #27 — VM Scale Sets & Load Balancer:** Deployed `vmss-homelab-web01` (Ubuntu Server 22.04 LTS, Uniform, Autoscaling, `HTTP/80` & `SSH/22`) behind `lb-homelab-web01` using a `Custom data` cloud-init script:
  ```bash
  #!/bin/bash
  apt-get update -y && apt-get install -y nginx
  echo "<h1>Live from Auto-Scaled Server: $(hostname)</h1>" > /var/www/html/index.html
  ```
  *Key Architecture Distinction:* **Load Balancing Rules** distribute incoming traffic across healthy backend instances, whereas **Inbound NAT Rules** map unique frontend ports directly to individual backend instances (e.g., direct SSH/RDP).

### 4. Microsoft Entra ID, RBAC & Governance
- **Mod 4 — Least-Privilege RBAC (`labuser1`):** Created `labuser1` and assigned security group `SG-Homelab-Readers` with `Reader` role on `RG-Homelab-India`; verified live read access and blocked start/write actions in InPrivate mode.
- **Ticket #23 — L1 Onboarding & RBAC Isolation:** Onboarded `amit.verma` via `SG-Azure-L1-Readers` (`Reader` role on `RG-Homelab-India`) and verified authorization blocks when attempting tag writes.
- **Ticket #24 — Sign-in Logs & Emergency Containment:** Verified Security Defaults MFA state, generated failed sign-ins, traced error code **`50126`** (invalid credentials) in Entra Sign-in logs, executed **`Revoke sessions`**, and blocked sign-in (`Account enabled = No`).

  ![Microsoft Entra ID Sign-in Log 50126](./screenshots/12-Entra-Signin-Logs.png)

- **Ticket #25 — B2B Guest Collaboration:** Invited external auditor (`#EXT#` UPN, `User type = Guest`) for least-privilege vendor access, followed by IAM role and test user cleanup.
- **Mod 14 — Azure Policy (`Allowed locations`):** Tested subscription-level region restriction (`Central India`), investigated Scope vs. Exclusions behavior and policy sync propagation, then removed the test assignment.
- **Mod 16 — Resource Locks, Advisor & Service Health:** Applied `Lock-Prod-Protect` on `VNet-Spoke-02`, verified `Delete` lock blocks deletion (`ScopeLocked`) and `Read-only` lock blocks even Tag writes, audited Azure Advisor & Service Health, then removed the lock.

### 5. CLI Automation, Diagnostics & FinOps
- **Mod 7 — Activity Log, Platform Metrics & Run Command:** Audited resource changes in Activity Log (JSON payload), monitored `Percentage CPU`, and executed `IPConfig` via VM Agent `Run command` without requiring RDP.

  ![Filtered Activity Log — View 1](./screenshots/03-Activity-Log.png)

  ![Filtered Activity Log — View 2](./screenshots/03-Activity-Log1.png)

- **Mod 10 — Ephemeral Cloud Shell, Tags & ARM Template:** Ran read-only inventory audits in Cloud Shell (Bash, `No storage account required`), applied cost-tracking tags, and exported the `sthomelabraja01` ARM JSON blueprint:
  ```bash
  az resource list --resource-group RG-Homelab-India --output table
  az vm list --show-details --output table
  az network nsg list --resource-group RG-Homelab-India --output table
  az group update --name RG-Homelab-India --tags Environment=Homelab Owner=Raja Purpose=Learning
  az group show --name RG-Homelab-India --query tags --output table
  ```

*(Transparency note: The optional Budget/Auto-shutdown Governance walkthrough and Module 17 Monitor Action Group Email Alert were intentionally skipped to prioritize core networking, PaaS, VMSS, and identity labs before trial expiration.)*

---

## Real-World Troubleshooting & Root-Cause Log

| # | Incident / Symptom | Root Cause | Resolution |
| :--- | :--- | :--- | :--- |
| 1 | `NotAvailableForSubscription` / missing B-series SKUs (`B1s`, `B2s`) in Central India | Free Trial regional capacity restrictions + `Trusted launch` hiding legacy B-series SKUs | Switched `Security type` to `Standard`, deployed in East US 2, and picked lowest-cost available SKU (`Standard_F1als_v7` / `Standard_D2ls_v7`) |
| 2 | Azure Portal showed *"Don't have a subscription?"* under `cloudadmin` | Entra ID Global Administrator does not automatically grant Azure RBAC subscription access | Signed into original owner account and assigned `Owner` RBAC on `Azure subscription 1` to `cloudadmin` |
| 3 | Unable to paste Azure Files script into `AZ-WIN-SRV01` RDP session | RDP clipboard sync dropped (`rdpclip.exe` / `.rdp` local resources setting) | Verified Clipboard redirection in `.rdp` → Local Resources and restarted `rdpclip.exe` inside the VM |
| 4 | Mounted `Z:` drive reported `102400.00 GB` free despite wanting a 5 GiB limit | Classic file share quota defaulted to `100 TiB` on `company-data` | Edited quota directly on `company-data` from `100 TiB` to `5 GiB` and verified file sync in Portal |
| 5 | `kv-homelab-raja01` returned *"You are unauthorized to view these contents"* to subscription `Owner` | Separation of Azure Management Plane (`Owner`) vs. Key Vault Data Plane (RBAC) | Assigned `Key Vault Secrets Officer` role to admin account (and `Key Vault Secrets User` to Web App Managed Identity) |
| 6 | Free `F1` App Service validation failed in Central India | Free-trial F1 instance quota set to `0` in Central India | Switched deployment region to one with available `F1` quota while keeping `Pricing plan = F1` and Application Insights `No` |
| 7 | `Allowed locations` Azure Policy did not block test NSG in East US | `RG-Homelab-India` was placed in **Exclusions** instead of **Scope**; ARM policy edits also lag ~5–15 min | Cleared Exclusions, confirmed `Policy enforcement = Enabled` and single allowed region, cleaned up test NSG, and removed test assignment |
| 8 | `aci-raja-demo01` timed out and `app-homelab-raja01` returned `403` | Browser (Brave) auto-upgraded Quickstart container URL to `https://` (`TCP/443`) while ACI listened on `http://` (`TCP/80`); Web App was stopped; Storage Firewall blocked changed IP | Used explicit `http://` (Incognito / HTTP allowed), confirmed `app-homelab-raja01` state, and updated `sthomelabraja01` networking access rules |
| 9 | VMSS `Autoscaling` radio button greyed out during creation | `Microsoft.Insights` resource provider was not registered on `Azure subscription 1` | Registered `Microsoft.Insights` under **Subscriptions → Resource providers** to unlock Autoscaling |
| 10 | Load Balancer `TCP/80` reported `0% healthy` (`172.17.0.4`, `172.17.0.5`) & lingering post-delete resources | Backend instances were not accepting `TCP/80` probe traffic; deleting VMSS alone left `lb-homelab-web01`, Public IP, and `vnet-eastus2` behind | Verified backend web listener / NSG port `80` requirements and explicitly deleted orphaned Load Balancer, Public IP, and VNet resources |

---

## FinOps & Cost-Control Habits Applied

- **Portal Deallocation Only:** Always used Azure Portal **Stop** → verified `Stopped (deallocated)` instead of Windows guest OS shutdown, stopping hourly compute charges (`~$0.1070/hr` on `AZ-WIN-SRV01`).
- **Zero Orphaned Resources:** Enabled `Delete public IP and NIC when VM is deleted`, detached and permanently deleted test disks/snapshots, and removed orphaned LB/Public IP/VNet resources after VMSS cleanup.
- **Avoided Fixed-Fee Traps:** Skipped Azure Bastion, Azure Firewall, NAT Gateways, Private Endpoints (used free Service Endpoints instead), Log Analytics / VM Insights, Premium Key Vault HSM, Logic Apps Standard, and Application Insights.
- **Free-Tier Selections:** Standard LRS storage, Standard Key Vault, Ephemeral Cloud Shell, Free `F1` App Service, Free Offer Azure SQL, and `Hot` Blob tier to avoid early-deletion penalties.

---

## Repository Structure

```text
Azure-Cloud-Infrastructure-Lab/
├── README.md
└── screenshots/
    ├── 01-RG-Overview-Tags.png
    ├── 02-Resource-Visualizer.png
    ├── 03-Activity-Log.png
    ├── 03-Activity-Log1.png
    ├── 04-VNet-Subnets-Peering.png
    ├── 05-VM-Networking-NSG.png
    ├── 06-NSG-ASG-RouteTable.png
    ├── 07-Storage-Shares-Blobs.png
    ├── 08-KeyVault-RBAC.png
    ├── 09-AppService-Identity.png
    ├── 10-Azure-SQL.png
    ├── 11-LogicApp-History.png
    └── 12-Entra-Signin-Logs.png
```

---

## Related Project

- **Hybrid Identity & Endpoint Management:** `Hybrid-EntraID-Intune-Lab` — On-premises Windows Server 2022 AD (`homelab.local`), Entra Connect Sync & Password Writeback, Hybrid Entra Join, Intune MDM, Win32/Store Apps, LAPS, Conditional Access live blocks, BitLocker, Android Work Profile, and Windows BYOD MAM.
