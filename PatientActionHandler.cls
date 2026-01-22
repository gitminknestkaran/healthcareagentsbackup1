public with sharing class PatientActionHandler {
    public class Request {
        @InvocableVariable(required=true)
        public String patientName;
        @InvocableVariable(required=true)
        public String email;
    }
    public class Response {
        @InvocableVariable
        public Boolean found;
        @InvocableVariable
        public Id patientId;
        @InvocableVariable
        public String patientName;
        @InvocableVariable
        public String email;
        @InvocableVariable
        public String bloodGroup;
        @InvocableVariable
        public String phone;
        @InvocableVariable
        public String dateoFBirth;
        @InvocableVariable
        public String message;  // e.g., “Found existing record”, or “Created new record” or “No action taken”
    }
    @InvocableMethod(label='Find Patient')
    public static List<Response> execute(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for(Request req : requests) {
            Response r = new Response();
            r.patientName = req.patientName;
            r.email = req.email;
            
            String searchName = '%' + req.patientName.trim() + '%';
            
            // Query for existing Patient
			List<Patient__c> patientList = [SELECT Id, Name__c, Blood_Group__c, Date_of_Birth__c, Phone__c, Email__c FROM Patient__c
                							WHERE Email__c = :req.email
                  							AND Name__c LIKE :searchName               							
            ];
            if(!patientList.isEmpty()) {
                Patient__c existing = patientList[0];
                r.found = true;
                r.patientId = existing.Id;
                r.bloodGroup = existing.Blood_Group__c;
                r.phone = existing.Phone__c;
                r.dateOfBirth = String.valueOf(existing.Date_of_Birth__c);
                r.message = 'Found existing Patient record.';
            } else {
                r.found = false;
                r.message = 'No Patient found.';
            }            
            responses.add(r);
        }

        return responses;
    }
}