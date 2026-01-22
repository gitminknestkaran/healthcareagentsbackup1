public class InsuranceCliamHandler {
    public static void createOppAndClaim(List<Insurance_Claim__c>newIC){
        List<Opportunity>opptoInsert = new List<Opportunity>();
        List<Claim__c>cliamtoInsert = new List<Claim__c>();
        for(Insurance_Claim__c Ic : newIC){
            if(Ic.Claim_Type__c == 'Cashless'){
                Claim__c c = new Claim__c();
                	c.Claim_Type__c = 'Cashless';
                	c.status__c = 'Submitted';
                	c.patientId__c = Ic.Patient__c;
                c.Insurance_Claim__c = Ic.Id;
                cliamtoInsert.add(c);
            }
			Opportunity opp = new Opportunity();
            	opp.Name = 'Opportunity For-'+Ic.Name;
            	opp.CloseDate = Ic.CreatedDate.date().addDays(5);
				opp.StageName = 'Claim Initiated (Pre-Hospitalization)';
            opptoInsert.add(opp);
            //cliamtoInsert.add(c);
        }
        if(!cliamtoInsert.isEmpty()){
            insert cliamtoInsert;
        }
        if(!opptoInsert.isEmpty()){
            insert opptoInsert;
        }
    }
    
     public static void createClaimDocuments(List<Insurance_Claim__c> newClaims) {

        List<Claim_Document__c> documentsToInsert = new List<Claim_Document__c>();

        // -------------------------------
        // Document rules by Claim Type
        // -------------------------------
        Map<String, List<String>> documentsByClaimType =new Map<String, List<String>>{
                'Cashless' => new List<String>{
                    'Claim Form',
                    'Policy Schedule',
                    'Claim Acknowledgement'
                },
                'Reimbursement' => new List<String>{
                    'Claim Form',
                    'Proof of Loss',
                    'Policy Schedule',
                    'Policy Wording'
                }
            };

        // -------------------------------
        // Create documents
        // -------------------------------
        for (Insurance_Claim__c claim : newClaims) {
            if (!documentsByClaimType.containsKey(claim.Claim_Type__c)) {
                continue;
            }

            List<String> requiredDocs = documentsByClaimType.get(claim.Claim_Type__c);

            for (String docType : requiredDocs) {
                Claim_Document__c doc = new Claim_Document__c();
                doc.Name = docType + ' For ' + claim.Name;
                doc.Insurance_Claim__c = claim.Id;
                doc.Document_Type__c = docType;
                doc.Mandatory__c = docType;
                doc.Received__c = false;

                documentsToInsert.add(doc);
            }
        }

        // -------------------------------
        // Insert documents
        // -------------------------------
        if (!documentsToInsert.isEmpty()) {
            insert documentsToInsert;
        }
    }
}