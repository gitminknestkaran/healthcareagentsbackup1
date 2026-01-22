public with sharing class GetMedicalHistoriesAction {
    public class MedicalHistorytInput {
        @InvocableVariable(label='Patient Name' required=true)
        public String patientName;
    }
    
    public class MedicalHistoryOutput {
        @InvocableVariable
        public String message;
    }
    
    @InvocableMethod(label='Get Patient Medical History' description='Gets the patients medical History by PatientName')
    public static List<MedicalHistoryOutput> getMedicalHistory(List<MedicalHistorytInput>inputList){
        
        List<MedicalHistoryOutput> result= new List<MedicalHistoryOutput>();
        
        Set<String>patientNames = new Set<String>();
        for(MedicalHistorytInput inputVar :inputList){
            patientNames.add(inputVar.patientName);
        }
        System.debug('patientNames'+patientNames);
        
        Map<String, Id> patientMap = new Map<String, Id>();
        for (Patient__c pat : [SELECT Id, Name__c FROM Patient__c WHERE Name__c IN :patientNames]) {
            patientMap.put(pat.Name__c, pat.Id);    
        }
        System.debug('patientMap'+patientMap);
        
        for(MedicalHistorytInput inputVar:inputList){
            
            MedicalHistoryOutput outVar = new MedicalHistoryOutput();
            
            if(!patientMap.containsKey(inputVar.patientName)) {
                outVar.message = 'Patient not found: ' + inputVar.patientName;
            } else {
				List<Medial_History__c>medicalHistorybyPatient = [SELECT Id,Alcohol_Use__c,Allergies__c,Blood_Type__c,Chronic_Conditions__c,Current_Medications__c,	Date_of_Birth__c,Dietary_Preferences__c,	Exercise__c,	Family_Medical_History__c,Gender__c,	Last_Checkup_Date__c,	Next_Scheduled_Visit__c,	Notes__c,	Past_Surgeries_Procedures__c,	Patient__c,Primary_Care_Physician__r.Name,	Smoking_Status__c 
                                                                  FROM Medial_History__c  WHERE Patient__c = :patientMap.get(inputVar.patientName)  LIMIT 1];
                System.debug('Medical History'+medicalHistorybyPatient);
                if(medicalHistorybyPatient.isEmpty()){
                    outVar.message = 'No medical history found for patient: ' + inputVar.patientName;
                }else{
                    Medial_History__c mh = medicalHistorybyPatient[0];
                    outVar.message = 'Medical history for ' + inputVar.patientName +
                                     ' | Blood Type: ' + mh.Blood_Type__c +
                                     ' | Allergies: ' + mh.Allergies__c +
                                     ' | Medications: ' + mh.Current_Medications__c +
                        			 ' | Chronic Conditio: ' + mh.Chronic_Conditions__c +
                        			 ' | Dietary Preferences: ' + mh.Dietary_Preferences__c +
									 ' | Exercise: '+ mh.Exercise__c +
                                     ' | Family Medical History: '+ mh.Family_Medical_History__c +
                                     ' | Last Checkup Date: '+ mh.Last_Checkup_Date__c+
                                     ' | Next Scheduled Visit: '+ mh.Next_Scheduled_Visit__c+
                                     ' | Notes: '+ mh.Notes__c+
                                     ' | Past Surgeries Procedures: '+ mh.Past_Surgeries_Procedures__c+
                                     ' | Primary Care Physician: '+ mh.Primary_Care_Physician__r.Name+ 
                                     ' | Smoking Status: '+ mh.Smoking_Status__c;
                }
                result.add(outVar);
            }
        }
        return result;   
    }
}