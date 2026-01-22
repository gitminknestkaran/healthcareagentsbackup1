public with sharing class PatientPermissionController {
    @AuraEnabled(cacheable=true)
    public static Boolean canCreatePatient() {
        return Schema.sObjectType.Patient__c.isCreateable();
    }
}