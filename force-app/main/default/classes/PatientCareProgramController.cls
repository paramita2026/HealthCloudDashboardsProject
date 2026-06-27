public with sharing class PatientCareProgramController {

    public class ProgramSummary {
        @AuraEnabled public Integer totalEnrollees;
        @AuraEnabled public Integer totalPrograms;
        @AuraEnabled public Integer totalCareRequests;
        @AuraEnabled public Integer totalObservations;
        @AuraEnabled public List<ProgramCount> enrolleesByProgram;
    }

    public class ProgramCount {
        @AuraEnabled public String programName;
        @AuraEnabled public Integer count;
        @AuraEnabled public Integer percentage;
    }

    public class CareRequestItem {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
        @AuraEnabled public String memberName;
        @AuraEnabled public Datetime createdDate;
    }

    public class ObservationItem {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
        @AuraEnabled public String category;
        @AuraEnabled public String status;
        @AuraEnabled public String value;
        @AuraEnabled public String patientName;
        @AuraEnabled public Datetime createdDate;
    }

    @AuraEnabled(cacheable=true)
    public static ProgramSummary getProgramSummary() {
        try {
            ProgramSummary summary = new ProgramSummary();
            summary.totalEnrollees    = [SELECT COUNT() FROM CareProgramEnrollee WHERE Status = 'Active'];
            summary.totalPrograms     = [SELECT COUNT() FROM CareProgram];
            summary.totalCareRequests = [SELECT COUNT() FROM CareRequest];
            summary.totalObservations = [SELECT COUNT() FROM CareObservation];

            List<AggregateResult> byProgram = [
                SELECT CareProgram.Name programName, COUNT(Id) total
                FROM CareProgramEnrollee
                WHERE Status = 'Active'
                GROUP BY CareProgram.Name
                ORDER BY COUNT(Id) DESC
            ];

            Integer maxCount = byProgram.isEmpty() ? 1 : (Integer) byProgram[0].get('total');
            summary.enrolleesByProgram = new List<ProgramCount>();
            for (AggregateResult ar : byProgram) {
                ProgramCount pc = new ProgramCount();
                pc.programName = (String)  ar.get('programName');
                pc.count       = (Integer) ar.get('total');
                pc.percentage  = maxCount > 0 ? (pc.count * 100 / maxCount) : 0;
                summary.enrolleesByProgram.add(pc);
            }

            return summary;
        } catch (Exception e) {
            throw new AuraHandledException('Error loading program summary: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<CareRequestItem> getRecentCareRequests() {
        try {
            List<CareRequestItem> items = new List<CareRequestItem>();
            for (CareRequest cr : [
                SELECT Id, Name, MemberFirstName, MemberLastName, CreatedDate
                FROM CareRequest
                ORDER BY CreatedDate DESC
                LIMIT 10
            ]) {
                CareRequestItem item = new CareRequestItem();
                item.id          = cr.Id;
                item.name        = cr.Name;
                item.memberName  = String.isNotBlank(cr.MemberFirstName)
                    ? (cr.MemberFirstName + ' ' + cr.MemberLastName).trim()
                    : '—';
                item.createdDate = cr.CreatedDate;
                items.add(item);
            }
            return items;
        } catch (Exception e) {
            throw new AuraHandledException('Error loading care requests: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<ObservationItem> getRecentObservations() {
        try {
            List<ObservationItem> items = new List<ObservationItem>();
            for (CareObservation obs : [
                SELECT Id, Name, Category, ObservationStatus, ObservedValueText,
                       NumericValue, ObservedSubject.Name, CreatedDate
                FROM CareObservation
                ORDER BY CreatedDate DESC
                LIMIT 10
            ]) {
                ObservationItem item = new ObservationItem();
                item.id          = obs.Id;
                item.name        = obs.Name;
                item.category    = String.isNotBlank(obs.Category) ? obs.Category : 'General';
                item.status      = obs.ObservationStatus;
                item.value       = String.isNotBlank(obs.ObservedValueText)
                    ? obs.ObservedValueText
                    : (obs.NumericValue != null ? String.valueOf(obs.NumericValue) : '—');
                item.patientName = (obs.ObservedSubject != null && String.isNotBlank(obs.ObservedSubject.Name))
                    ? obs.ObservedSubject.Name
                    : '—';
                item.createdDate = obs.CreatedDate;
                items.add(item);
            }
            return items;
        } catch (Exception e) {
            throw new AuraHandledException('Error loading observations: ' + e.getMessage());
        }
    }
}
