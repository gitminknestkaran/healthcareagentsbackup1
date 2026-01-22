@IsTest
public class GetMedicalReportTest {

    // 1️⃣ Patient Not Found
    @IsTest
    static void testPatientNotFound() {

        GetMedicalReport.MedicalRecordInput inp =
            new GetMedicalReport.MedicalRecordInput();
        inp.patientName = 'Unknown Patient';

        Test.startTest();
        List<GetMedicalReport.MedicalRecordOutput> res =
            GetMedicalReport.getMedicalRecord(
                new List<GetMedicalReport.MedicalRecordInput>{ inp }
            );
        Test.stopTest();

        System.assertEquals(0, res.size());
        //System.assert(res[0].message.contains('Patient not found'));
    }


    // 2️⃣ Patient exists but NO Medical Record
    @IsTest
    static void testNoMedicalRecord() {

        // Insert a patient
        Patient__c p = new Patient__c(Name__c = 'Test Patient');
        insert p;

        // Reload actual Name__c
        p = [SELECT Name__c FROM Patient__c WHERE Id = :p.Id];

        GetMedicalReport.MedicalRecordInput inp =
            new GetMedicalReport.MedicalRecordInput();
        inp.patientName = p.Name__c;

        Test.startTest();
        List<GetMedicalReport.MedicalRecordOutput> res =
            GetMedicalReport.getMedicalRecord(
                new List<GetMedicalReport.MedicalRecordInput>{ inp }
            );
        Test.stopTest();

        System.assertEquals(1, res.size());
        System.assert(res[0].message.contains('No medical history found'));
    }


    // 3️⃣ Patient exists WITH a medical record
    @IsTest
    static void testMedicalRecordFound() {

        // Insert a patient
        Patient__c p = new Patient__c(Name__c = 'Patient With History');
        insert p;

        // Reload
        p = [SELECT Name__c FROM Patient__c WHERE Id = :p.Id];

        // Insert Medical Record (Auto Number Name handled by Salesforce)
        Medical_Record__c rec = new Medical_Record__c(
            Patient__c = p.Id,
            Date__c = Date.today(),
            Type__c = 'Diagnosis',
            Details__c = 'Routine checkup'
        );
        insert rec;

        GetMedicalReport.MedicalRecordInput inp =
            new GetMedicalReport.MedicalRecordInput();
        inp.patientName = p.Name__c;

        Test.startTest();
        List<GetMedicalReport.MedicalRecordOutput> res =
            GetMedicalReport.getMedicalRecord(
                new List<GetMedicalReport.MedicalRecordInput>{ inp }
            );
        Test.stopTest();

        System.assertEquals(1, res.size());
        System.assert(res[0].message.contains('Medical Record for'));
        System.assert(res[0].message.contains('Routine checkup'));
    }
}