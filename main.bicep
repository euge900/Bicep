module vm1 'vm1.bicep' = {
    name:'myvm'
    params: {
        computername: 'mynewvm'
        hostname: 'mynewvm'
        location: 'eastus'
        osdiskname: 'mynewvm_disk'
        username: 'mynewvmuser1'
        
    }
}
