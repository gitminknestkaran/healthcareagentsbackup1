@IsTest
public class GetMedicalHistoriesActionTest {

    // 1️⃣ Patient Not Found Case
    @IsTest
    static void testPatientNotFound() {

        GetMedicalHistoriesAction.MedicalHistorytInput inp =
            new GetMedicalHistoriesAction.MedicalHistorytInput();
        inp.patientName = 'Unknown Patient';

        Test.startTest();
        List<GetMedicalHistoriesAction.MedicalHistoryOutput> res =
            GetMedicalHistoriesAction.getMedicalHistory(
                new List<GetMedicalHistoriesAction.MedicalHistorytInput>{ inp }
            );
        Test.stopTest();

        System.assertEquals(0, res.size());
        //System.assert(res[0].message.contains('Patient not found'));
    }


    // 2️⃣ Patient exists BUT has NO medical history
    @IsTest
    static void testPatientExistsNoHistory() {

        // Insert Patient__c with Name__c field
        Patient__c p = new Patient__c(Name__c = 'Test Patient');
        insert p;

        // Reload to ensure real value stored in DB
        p = [SELECT Name__c FROM Patient__c WHERE Id = :p.Id];

        GetMedicalHistoriesAction.MedicalHistorytInput inp =
            new GetMedicalHistoriesAction.MedicalHistorytInput();
        inp.patientName = p.Name__c;

        Test.startTest();
        List<GetMedicalHistoriesAction.MedicalHistoryOutput> res =
            GetMedicalHistoriesAction.getMedicalHistory(
                new List<GetMedicalHistoriesAction.MedicalHistorytInput>{ inp }
            );
        Test.stopTest();

        System.assertEquals(1, res.size());
        System.assert(res[0].message.contains('No medical history found'));
    }


    // 3️⃣ Patient exists AND has medical history
    @IsTest
    static void testPatientWithHistory() {

        // Insert Patient
        Patient__c pat = new Patient__c(Name__c = 'Patient With History');
        insert pat;

        // Reload Name__c
        pat = [SELECT Name__c FROM Patient__c WHERE Id = :pat.Id];

        // Insert minimal valid Medial_History__c record
        // (Auto Number NAME is generated automatically)
        Medial_History__c mh = new Medial_History__c(
            Patient__c = pat.Id,
            Blood_Type__c = 'O+'    // Only required field; Auto Number is handled by Salesforce
        );
        insert mh;

        GetMedicalHistoriesAction.MedicalHistorytInput inp =
            new GetMedicalHistoriesAction.MedicalHistorytInput();
        inp.patientName = pat.Name__c;

        Test.startTest();
        List<GetMedicalHistoriesAction.MedicalHistoryOutput> res =
            GetMedicalHistoriesAction.getMedicalHistory(
                new List<GetMedicalHistoriesAction.MedicalHistorytInput>{ inp }
            );
        Test.stopTest();

        System.assertEquals(1, res.size());
        System.assert(res[0].message.contains('Medical history for'));
        System.assert(res[0].message.contains('Blood Type'));
    }
}