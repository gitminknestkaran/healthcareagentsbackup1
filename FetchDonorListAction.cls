public with sharing class FetchDonorListAction {

    @InvocableMethod(label='Fetch Donor List' description='Fetch donors and patients with requested blood group')
    public static List<String> fetchDonors(List<BloodRequest> requests) {
        List<String> results = new List<String>();

        for (BloodRequest req : requests) {
            if (String.isBlank(req.BloodGroup)) {
                results.add('⚠️ Please provide a valid blood group to search.');
                continue;
            }

            // Query Donors
            List<Blood_Donor__c> donors = [
                SELECT Donor_Name__c, Blood_Group__c, Email__c, Phone__c
                FROM Blood_Donor__c
                WHERE Blood_Group__c = :req.BloodGroup
            ];

            // Query Patients (optional)
            List<Patient__c> patients = [
                SELECT Name, Blood_Group__c, Email__c, Phone__c
                FROM Patient__c
                WHERE Blood_Group__c = :req.BloodGroup
            ];

            if (donors.isEmpty() && patients.isEmpty()) {
                results.add('❌ No donors or patients found with blood group ' + req.BloodGroup);
            } else {
                String output = '🩸 Available records for ' + req.BloodGroup + ':\n';

                if (!donors.isEmpty()) {
                    output += '\n🩷 **Donors:**\n';
                    for (Blood_Donor__c d : donors) {
                        output += '- ' + d.Donor_Name__c + ' | ' + d.Phone__c + ' | ' + d.Email__c + '\n';
                    }
                }

                if (!patients.isEmpty()) {
                    output += '\n👩‍⚕️ **Patients:**\n';
                    for (Patient__c p : patients) {
                        output += '- ' + p.Name + ' | ' + p.Phone__c + ' | ' + p.Email__c + '\n';
                    }
                }

                results.add(output);
            }
        }

        return results;
    }

    public class BloodRequest {
        @InvocableVariable(label='Blood Group' required=true)
        public String BloodGroup;
    }
}