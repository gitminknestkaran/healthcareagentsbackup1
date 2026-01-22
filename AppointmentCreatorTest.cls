@IsTest
public class AppointmentCreatorTest {

    @IsTest
    static void testCreateAppointmentsFullCoverage() {

        // 1. Create test doctor
        Doctor__c doc = new Doctor__c(Name = 'Dr Sam');
        insert doc;

        // 2. Create test patient
        Patient__c pat = new Patient__c(Name__c = 'John Miller');
        insert pat;

        // Prepare inputs
        List<AppointmentCreator.AppointmentInput> inputs = new List<AppointmentCreator.AppointmentInput>();

        // --- SUCCESS CASE ---
        AppointmentCreator.AppointmentInput success = new AppointmentCreator.AppointmentInput();
        success.appointmentName = 'Checkup';
        success.appointmentDateTime = System.now().addDays(1);
        success.doctorName = 'Dr Sam';
        success.patientName = 'John Miller';
        success.notes = 'Bring reports';
        success.reasonForVisit = 'General Checkup';
        inputs.add(success);

        // --- DOCTOR NOT FOUND CASE ---
        AppointmentCreator.AppointmentInput missingDoctor = new AppointmentCreator.AppointmentInput();
        missingDoctor.appointmentName = 'Visit';
        missingDoctor.appointmentDateTime = System.now().addDays(2);
        missingDoctor.doctorName = 'UnknownDoc';
        missingDoctor.patientName = 'John Miller';
        missingDoctor.reasonForVisit = 'Fever';
        inputs.add(missingDoctor);

        // --- PATIENT NOT FOUND CASE ---
        AppointmentCreator.AppointmentInput missingPatient = new AppointmentCreator.AppointmentInput();
        missingPatient.appointmentName = 'Visit 2';
        missingPatient.appointmentDateTime = System.now().addDays(3);
        missingPatient.doctorName = 'Dr Sam';
        missingPatient.patientName = 'UnknownPatient';
        missingPatient.reasonForVisit = 'Pain';
        inputs.add(missingPatient);

        // Call method
        Test.startTest();
        List<AppointmentCreator.AppointmentOutput> results =
            AppointmentCreator.createAppointments(inputs);
        Test.stopTest();

        System.assertEquals(3, results.size(), 'Three outputs expected');

        // SUCCESS CASE
        System.assertNotEquals(null, results[0].appointmentId, 'Success case must insert');
        System.assert(results[0].message.contains('doctor: Dr Sam'));

        // DOCTOR NOT FOUND CASE
        System.assertEquals(null, results[1].appointmentId);
        System.assert(results[1].message.contains('Doctor not found'));

        // PATIENT NOT FOUND CASE
        System.assertEquals(null, results[2].appointmentId);
        System.assert(results[2].message.contains('Patient not found'));

        // Verify appointment really inserted
        List<Appointment__c> appts = [SELECT Id FROM Appointment__c];
        System.assertEquals(1, appts.size(), 'Only one appointment should be created');
    }
}