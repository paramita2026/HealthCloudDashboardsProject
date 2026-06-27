public with sharing class CaseDashboardController {

    public class CaseSummary {
        @AuraEnabled public List<StatusCount> statusData;
        @AuraEnabled public Integer totalCases;
        @AuraEnabled public Integer openCases;
        @AuraEnabled public Integer escalatedCases;
        @AuraEnabled public Integer closedCases;
    }

    public class StatusCount {
        @AuraEnabled public String status;
        @AuraEnabled public Integer count;
        @AuraEnabled public Integer percentage;
    }

    @AuraEnabled(cacheable=true)
    public static CaseSummary getCaseSummary() {
        try {
            List<AggregateResult> rows = [
                SELECT Status, COUNT(Id) total
                FROM Case
                GROUP BY Status
                ORDER BY COUNT(Id) DESC
            ];

            CaseSummary summary = new CaseSummary();
            summary.statusData    = new List<StatusCount>();
            summary.totalCases    = 0;
            summary.openCases     = 0;
            summary.escalatedCases = 0;
            summary.closedCases   = 0;

            Integer maxCount = 0;
            for (AggregateResult ar : rows) {
                Integer cnt = (Integer) ar.get('total');
                if (cnt > maxCount) maxCount = cnt;
            }

            for (AggregateResult ar : rows) {
                String st  = (String)  ar.get('Status');
                Integer cnt = (Integer) ar.get('total');

                StatusCount sc  = new StatusCount();
                sc.status       = st;
                sc.count        = cnt;
                sc.percentage   = maxCount > 0 ? (cnt * 100 / maxCount) : 0;
                summary.statusData.add(sc);

                summary.totalCases += cnt;
                if (st == 'Closed') {
                    summary.closedCases += cnt;
                } else {
                    summary.openCases += cnt;
                    if (st == 'Escalated') {
                        summary.escalatedCases = cnt;
                    }
                }
            }

            return summary;

        } catch (Exception e) {
            throw new AuraHandledException('Error loading case summary: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Case> getEscalatedCases() {
        try {
            return [
                SELECT Id, CaseNumber, Subject, Priority, CreatedDate, Owner.Name
                FROM Case
                WHERE Status = 'Escalated'
                ORDER BY CreatedDate ASC
                LIMIT 10
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error loading escalated cases: ' + e.getMessage());
        }
    }
}
