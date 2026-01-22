public with sharing class RegisterDonorAction {
    
    // This class will be called by Agentforce / Flow / Prompt Builder
    @InvocableMethod(label='Register Blood Donor' description='Registers a new blood donor into the Blood_Donor__c object')
    public static List<String> registerDonor(List<DonorRequest> donorRequests) {

        List<String> results = new List<String>();

        for (DonorRequest req : donorRequests) {
            try {
                // Create new donor record
                Blood_Donor__c donor = new Blood_Donor__c();
                donor.Donor_Name__c = req.DonorName;
                donor.Blood_Group__c = req.BloodGroup;
                donor.Email__c = req.Email;
                donor.Phone__c = req.Phone;
                donor.Address__c = req.Address;
                donor.Registration_Date__c = Date.today();

                insert donor;

                results.add('✅ Donor Registered Successfully: ' + req.DonorName);
            } catch (Exception e) {
                results.add('⚠️ Error while registering donor: ' + e.getMessage());
            }
        }
        return results;
    }

    // Input class for agent or flow
    public class DonorRequest {
        @InvocableVariable(label='Donor Name' required=true)
        public String DonorName;

        @InvocableVariable(label='Blood Group' required=true)
        public String BloodGroup;

        @InvocableVariable(label='Email')
        public String Email;

        @InvocableVariable(label='Phone')
        public String Phone;

        @InvocableVariable(label='Address')
        public String Address;
    }
}