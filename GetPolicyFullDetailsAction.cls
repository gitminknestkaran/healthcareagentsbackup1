public with sharing class GetPolicyFullDetailsAction { 

    public class Request {
        @InvocableVariable(required=true)
        public String patientNumber;   // AutoNumber from Patient (e.g., P-000123)
    }

    public class Response {

        @InvocableVariable public Date startDate;
        @InvocableVariable public Date endDate;

        @InvocableVariable public String policyNumber;
        @InvocableVariable public String groupNumber;
        @InvocableVariable public String planType;
        @InvocableVariable public String status;
        @InvocableVariable public String coverageTier;
        @InvocableVariable public String providerName;

        @InvocableVariable public String message;
    }

    @InvocableMethod(
        label='Get Full Policy Details'
        description='Returns full policy details using Patient AutoNumber.'
    )
    public static List<Response> getPolicyDetails(List<Request> requests) {

        List<Response> results = new List<Response>();

        for (Request r : requests) {
            Response res = new Response();

            // STEP 1 — Find Patient record using AutoNumber
            List<Patient__c> patientList = [
                SELECT Id, Name
                FROM Patient__c
                WHERE Name = :r.patientNumber
                LIMIT 1
            ];

            if (patientList.isEmpty()) {
                res.message = 'No patient found with Patient Number: ' + r.patientNumber;
                results.add(res);
                continue;
            }

            Id patientId = patientList[0].Id;

            // STEP 2 — Fetch policy using the Lookup field PatientId__c
            List<Insurance_Policy__c> policyList = [
                SELECT 
                    Id,
                    Plan_Type__c,
                    Policy_Number__c,
                    Group_Number__c,
                    Start_Date__c,
                    End_Date__c,
                    Status__c,
                    Coverage_Tier__c,
                    Provider_Id__r.Name__c
                FROM Insurance_Policy__c
                WHERE PatientId__c = :patientId
                LIMIT 1
            ];

            if (policyList.isEmpty()) {
                res.message = 'No policy found for Patient Number: ' + r.patientNumber;
            } else {
                Insurance_Policy__c p = policyList[0];

                res.startDate    = p.Start_Date__c;
                res.endDate      = p.End_Date__c;

                res.policyNumber = p.Policy_Number__c;
                res.groupNumber  = p.Group_Number__c;
                res.planType     = p.Plan_Type__c;
                res.status       = p.Status__c;
                res.coverageTier = p.Coverage_Tier__c;
                res.providerName = (p.Provider_Id__r != null) ? p.Provider_Id__r.Name__c : null;

                res.message = 
                    'Your policy is active from ' + p.Start_Date__c + 
                    ' to ' + p.End_Date__c + 
                    '. Here are your full policy details.';               
            }

            results.add(res);
        }

        return results;
    }
}