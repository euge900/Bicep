// main.bicep
param location string = resourceGroup().location
param vmSize string = 'Standard_DS1_v2'
param adminUsername string
@secure()
param adminPassword string

param vm1Name string = 'vm1'
param vm2Name string = 'vm-with-kv'

// Key Vault related params for vmwithkeyvaultaccess.bicep
param keyVaultResourceId string = ''
param accessPrincipalId string = ''

module vm1Module 'vm1.bicep' = {
    name: 'deployVm1'
    params: {
        location: location
        vmName: vm1Name
        vmSize: vmSize
        adminUsername: adminUsername
        adminPassword: adminPassword
    }
}

module vmWithKvModule 'vmwithkeyvaultaccess.bicep' = {
    name: 'deployVmWithKeyVaultAccess'
    params: {
        location: location
        vmName: vm2Name
        vmSize: vmSize
        adminUsername: adminUsername
        adminPassword: adminPassword
        keyVaultResourceId: keyVaultResourceId
        accessPrincipalId: accessPrincipalId
    }
}
