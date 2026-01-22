@IsTest
public class FindMatchingDonorsTest {

    // 1️⃣ Empty request list → should return empty
    @IsTest
    static void testEmptyRequest() {
        Test.startTest();
        List<FindMatchingDonors.Response> res =
            FindMatchingDonors.findDonors(new List<FindMatchingDonors.Request>());
        Test.stopTest();

        System.assertEquals(0, res.size());
    }

    // 2️⃣ Blank blood group → should return empty
    @IsTest
    static void testBlankBloodGroup() {
        FindMatchingDonors.Request r = new FindMatchingDonors.Request();
        r.bloodGroup = '';

        Test.startTest();
        List<FindMatchingDonors.Response> res =
            FindMatchingDonors.findDonors(new List<FindMatchingDonors.Request>{ r });
        Test.stopTest();

        System.assertEquals(0, res.size());
    }

    // 3️⃣ No matching donors → empty response
    @IsTest
    static void testNoMatches() {
        FindMatchingDonors.Request r = new FindMatchingDonors.Request();
        r.bloodGroup = 'A+';

        Test.startTest();
        List<FindMatchingDonors.Response> res =
            FindMatchingDonors.findDonors(new List<FindMatchingDonors.Request>{ r });
        Test.stopTest();

        System.assertEquals(0, res.size());
    }

    // 4️⃣ Matching donors → return results
    @IsTest
    static void testMatchingDonors() {

        // Insert test data that passes your org validation (+91 phone)
        insert new Patient__c(
            Name__c = 'John Doe',
            Email__c = 'john@example.com',
            Phone__c = '+919999999991',
            Blood_Group__c = 'O+'
        );

        insert new Patient__c(
            Name__c = 'Jane Smith',
            Email__c = 'jane@example.com',
            Phone__c = '+919999999992',
            Blood_Group__c = 'O+'
        );

        FindMatchingDonors.Request r = new FindMatchingDonors.Request();
        r.bloodGroup = 'O+';

        Test.startTest();
        List<FindMatchingDonors.Response> res =
            FindMatchingDonors.findDonors(new List<FindMatchingDonors.Request>{ r });
        Test.stopTest();

        System.assertEquals(2, res.size());
        System.assertEquals('O+', res[0].BloodGroup);
    }
}