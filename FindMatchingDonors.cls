public with sharing class FindMatchingDonors {
    
    public class Request {
        @InvocableVariable(required=true description='Blood group to search for')
        public String bloodGroup;
    }

    public class Response {
        @InvocableVariable public String Name;
        @InvocableVariable public String Email;
        @InvocableVariable public String Phone;
        @InvocableVariable public String BloodGroup;
    }

    @InvocableMethod(
        label='Find Matching Donors'
        description='Finds patients who have the specified blood group and returns their details.'
    )
    public static List<Response> findDonors(List<Request> requests) {
        List<Response> results = new List<Response>();

        if (requests.isEmpty() || String.isBlank(requests[0].bloodGroup)) {
            return results;
        }

        String targetGroup = requests[0].bloodGroup.trim();

        // Query all patients with the same blood group
        List<Patient__c> donors = [
            SELECT Name__c, Email__c, Phone__c, Blood_Group__c
            FROM Patient__c
            WHERE Blood_Group__c = :targetGroup
            ORDER BY Name__c
            LIMIT 100
        ];

        for (Patient__c p : donors) {
            Response res = new Response();
            res.Name = p.Name__c;       
            res.Email = p.Email__c;
            res.Phone = p.Phone__c;
            res.BloodGroup = p.Blood_Group__c;
            results.add(res);
        }

        return results;
    }
}