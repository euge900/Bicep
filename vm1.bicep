param location string = resourceGroup().location
param username string = 'user1'
param hostname string = 'vm1'
param osdiskname string = 'diskname'
param computername string = 'computername'
param keyvaultname string = 'thatkeyvault'
param secretname string = 'verysecredive'

resource keyvault 'Microsoft.KeyVault/vaults@2025-05-01' existing = {
  name: keyvaultname
}

resource keyVaultSecret 'Microsoft.KeyVault/vaults/secrets@2019-09-01' existing = {
  parent: keyvault
  name: secretname
}

var adminpwd = reference(keyVaultSecret.id, )


resource windowsVM 'Microsoft.Compute/virtualMachines@2020-12-01' = {
  name: hostname
  location: location
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_A2_v2'
    }
    osProfile: {
      computerName: computername
      adminUsername: username
      adminPassword: 'adminPassword'
    }
    storageProfile: {
      imageReference: {
        publisher: 'MicrosoftWindowsServer'
        offer: 'WindowsServer'
        sku: '2012-R2-Datacenter'
        version: 'latest'
      }
      osDisk: {
        name: osdiskname
        caching: 'ReadWrite'
        createOption: 'FromImage'
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: 'id'
        }
      ]
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri:  'storageUri'
      }
    }
  }
}
