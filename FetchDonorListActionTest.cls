@IsTest
public class FetchDonorListActionTest {

    @IsTest
    static void testAllCases() {

        List<FetchDonorListAction.BloodRequest> reqs = new List<FetchDonorListAction.BloodRequest>();

        // ---- 1️⃣ Blank blood group ----
        FetchDonorListAction.BloodRequest r1 = new FetchDonorListAction.BloodRequest();
        r1.BloodGroup = '';
        reqs.add(r1);

        // ---- 2️⃣ No donors + no patients ----
        FetchDonorListAction.BloodRequest r2 = new FetchDonorListAction.BloodRequest();
        r2.BloodGroup = 'A+';
        reqs.add(r2);

        // ---- 3️⃣ Donor only ----
        insert new Blood_Donor__c(
            Donor_Name__c = 'Donor Only',
            Blood_Group__c = 'B+',
            Email__c = 'd1@test.com',
            Phone__c = '+919999999991'
        );

        FetchDonorListAction.BloodRequest r3 = new FetchDonorListAction.BloodRequest();
        r3.BloodGroup = 'B+';
        reqs.add(r3);

        // ---- 4️⃣ Patient only ----
        insert new Patient__c(
            Blood_Group__c = 'AB+',
            Email__c = 'p1@test.com',
            Phone__c = '+919999999992'
        );

        FetchDonorListAction.BloodRequest r4 = new FetchDonorListAction.BloodRequest();
        r4.BloodGroup = 'AB+';
        reqs.add(r4);

        // ---- 5️⃣ Both donor + patient ----
        insert new Blood_Donor__c(
            Donor_Name__c = 'Donor Two',
            Blood_Group__c = 'O+',
            Email__c = 'd2@test.com',
            Phone__c = '+919999999993'
        );

        insert new Patient__c(
            Blood_Group__c = 'O+',
            Email__c = 'p2@test.com',
            Phone__c = '+919999999994'
        );

        FetchDonorListAction.BloodRequest r5 = new FetchDonorListAction.BloodRequest();
        r5.BloodGroup = 'O+';
        reqs.add(r5);

        // ---- RUN TEST ----
        Test.startTest();
        List<String> results = FetchDonorListAction.fetchDonors(reqs);
        Test.stopTest();

        System.assertEquals(5, results.size());
    }
}