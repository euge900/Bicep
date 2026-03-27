// Untitled-1.bicep
// Creates a simple Windows VM. VM admin password is read from an existing Key Vault secret (no plaintext).

param keyVaultName string
param secretName string
param adminUsername string = 'azureuser'
param vmSize string = 'Standard_DS1_v2'

var vmName = 'vm-${uniqueString(resourceGroup().id)}'
var location = resourceGroup().location
var windowsServerVersion = '2019-Datacenter' // e.g. '2019-Datacenter', '2022-Datacenter'

resource kv 'Microsoft.KeyVault/vaults@2019-09-01' existing = {
    name: keyVaultName
}

resource kvSecret 'Microsoft.KeyVault/vaults/secrets@2016-10-01' existing = {
    parent: kv
    name: secretName
}

// Read secret value at deployment time (no plaintext in this file)
var adminPassword = reference(kvSecret.id, '2016-10-01').value

// Networking
resource vnet 'Microsoft.Network/virtualNetworks@2021-05-01' = {
    name: '${vmName}-vnet'
    location: location
    properties: {
        addressSpace: { addressPrefixes: [ '10.0.0.0/16' ] }
        subnets: [
            {
                name: 'default'
                properties: { addressPrefix: '10.0.0.0/24' }
            }
        ]
    }
}

resource pip 'Microsoft.Network/publicIPAddresses@2021-05-01' = {
    name: '${vmName}-pip'
    location: location
    sku: { name: 'Basic' }
    properties: { publicIPAllocationMethod: 'Dynamic' }
}

resource nic 'Microsoft.Network/networkInterfaces@2021-05-01' = {
    name: '${vmName}-nic'
    location: location
    properties: {
        ipConfigurations: [
            {
                name: 'ipconfig1'
                properties: {
                    subnet: { id: vnet.properties.subnets[0].id }
                    privateIPAllocationMethod: 'Dynamic'
                    publicIPAddress: { id: pip.id }
                }
            }
        ]
    }
}

// VM here
resource vm 'Microsoft.Compute/virtualMachines@2021-07-01' = {
    name: vmName
    location: location
    properties: {
        hardwareProfile: { vmSize: vmSize }
        osProfile: {
            computerName: vmName
            adminUsername: adminUsername
            adminPassword: adminPassword
            windowsConfiguration: { provisionVMAgent: true; enableAutomaticUpdates: true }
        }
        storageProfile: {
            imageReference: {
                publisher: 'MicrosoftWindowsServer'
                offer: 'WindowsServer'
                sku: windowsServerVersion
                version: 'latest'
            }
            osDisk: {
                createOption: 'FromImage'
                managedDisk: { storageAccountType: 'Standard_LRS' }
                name: '${vmName}-osdisk'
            }
        }
        networkProfile: {
            networkInterfaces: [
                { id: nic.id; properties: { primary: true } }
            ]
        }
    }
}
