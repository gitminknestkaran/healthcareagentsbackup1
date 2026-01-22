public with sharing class AppointmentCreator {

    // Wrapper class for input
    public class AppointmentInput {
        @InvocableVariable(label='Appointment Name' required=true)
        public String appointmentName;

        @InvocableVariable(label='Appointment DateTime' required=true)
        public Datetime appointmentDateTime;

        @InvocableVariable(label='Doctor Name' required=true)
        public String doctorName;

        @InvocableVariable(label='Patient Name' required=true)
        public String patientName;

        @InvocableVariable(label='Notes')
        public String notes;

        @InvocableVariable(label='Reason for Visit' required=true)
        public String reasonForVisit;
    }

    // Wrapper class for output
    public class AppointmentOutput {
        @InvocableVariable
        public Id appointmentId;

        @InvocableVariable
        public String message;
    }

    @InvocableMethod(label='Create Appointments' description='Creates doctor-patient appointment records using doctor and patient names')
    public static List<AppointmentOutput> createAppointments(List<AppointmentInput> inputList) {
        List<AppointmentOutput> outputList = new List<AppointmentOutput>();
        List<Appointment__c> appointmentsToInsert = new List<Appointment__c>();

        // Collect all doctor and patient names to query at once
        Set<String> doctorNames = new Set<String>();
        Set<String> patientNames = new Set<String>();
        for (AppointmentInput inputVar : inputList) {
            doctorNames.add(inputVar.doctorName);
            patientNames.add(inputVar.patientName);
        }
		System.debug('doctorNames'+doctorNames);
		System.debug('patientNames'+patientNames);
        // Query doctors by name
        Map<String, Id> doctorMap = new Map<String, Id>();
        for (Doctor__c doc : [SELECT Id, Name FROM Doctor__c WHERE Name IN :doctorNames]) {
            doctorMap.put(doc.Name, doc.Id);
        }

        // Query patients by name
        Map<String, Id> patientMap = new Map<String, Id>();
        for (Patient__c pat : [SELECT Id, Name__c FROM Patient__c WHERE Name__c IN :patientNames]) {
            patientMap.put(pat.Name__c, pat.Id);
            
        }
		System.debug('patientMap'+patientMap);
        // Prepare appointments
        for (AppointmentInput inputVar : inputList) {
            AppointmentOutput outVar = new AppointmentOutput();

            if (!doctorMap.containsKey(inputVar.doctorName)) {
                outVar.appointmentId = null;
                outVar.message = 'Doctor not found: ' + inputVar.doctorName;
            } else if (!patientMap.containsKey(inputVar.patientName)) {
                outVar.appointmentId = null;
                outVar.message = 'Patient not found: ' + inputVar.patientName;
            } else {
                Appointment__c appt = new Appointment__c();
                appt.Name = inputVar.appointmentName;
                appt.Appointment_DateTime__c = inputVar.appointmentDateTime;
                appt.Doctor__c = doctorMap.get(inputVar.doctorName);
                appt.Patient__c = patientMap.get(inputVar.patientName);
                appt.Notes__c = inputVar.notes;
                appt.Reason_for_Visit__c = inputVar.reasonForVisit;
                appt.Status__c = 'Scheduled';

                appointmentsToInsert.add(appt);
                outVar.message = 'Appointment prepared for doctor: ' + inputVar.doctorName + ', patient: ' + inputVar.patientName;
            }

            outputList.add(outVar);
        }

        // Insert appointments
        if (!appointmentsToInsert.isEmpty()) {
            try {
                insert appointmentsToInsert;
                Integer i = 0;
                for (Appointment__c appt : appointmentsToInsert) {
                    // Assign inserted Ids to outputs
                    while(i < outputList.size() && outputList[i].appointmentId != null) i++;
                    if(i < outputList.size()) outputList[i].appointmentId = appt.Id;
                }
            } catch (DmlException e) {
                for (AppointmentOutput outVar : outputList) {
                    if (outVar.appointmentId == null) {
                        outVar.message += ' | Error: ' + e.getMessage();
                    }
                }
            }
        }

        return outputList;
    }
}