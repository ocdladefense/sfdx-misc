public with sharing class ReportAttachmentController {
    
    
    public Id reportId {get; set;}
    
    public Map<Id,SaasantAutomation> automations {get; private set;}
    
    public Id selectedAutomation {get; set;}
    
    
    
    public ReportAttachmentController() {
        
        SaasantAutomation a1 = new SaasantAutomation('00OVJ000001KcJt', 'SalesReceipt', 'qbo@saasant.io', '960A5FF8-ADF3-49F3-BDBF-8798E6B82DAD');
        SaasantAutomation a2 = new SaasantAutomation('00OVJ000005yrOL', 'Invoice', 'autoqbo-201651-invoice@saasant.io', '960A5FF8-ADF3-49F3-BDBF-8798E6B82DAD');
        automations = new Map<Id,SaasantAutomation>();
        automations.put('00OVJ000001KcJt', a1);
        automations.put('00OVJ000005yrOL', a2);
        
        Map<String,String> params = ApexPages.currentPage().getParameters();
        this.selectedAutomation = null != params.get('id') ? (Id)params.get('id') : '00OVJ000001KcJt';
        this.reportId = this.selectedAutomation;
    }

    
    public List<SelectOption> getOptions() {
        List<SelectOption> opts = new List<SelectOption>();
        
        for(String key : this.automations.keySet()) {
            opts.add(new SelectOption(key, this.automations.get(key).toString()));
        }
        
        return opts;
    }
    
    
    public virtual void setFieldValue(String fieldValue) {
        this.reportId = fieldValue;
    }
    
    
    public virtual String getFieldValue() {
        return this.reportId;
    }
    
    
    
    /**
    * Save the result of the rich text edit session.
    * Results are saved to fieldName and fieldValue using the SObject.put() method.
    * We redirect with the same PageReference variables.
    */
    public virtual PageReference doSubmit() {

        SaasantAutomation a = this.automations.get(this.selectedAutomation);
        
        ReportAttachment report = new ReportAttachment(a.reportId);
        report.run();
        
        
		Blob iso88591Blob = report.getData();

		System.debug(iso88591Blob);

    
        // 1. Convert the Blob to its hexadecimal representation.
        String hex = EncodingUtil.convertToHex(iso88591Blob);
    
        // 2. Escape the hex string into URL-encoded format, which tricks
        //    the URL-decoder into processing it byte-by-byte.
        //    Example: 'C3A4' (hex) becomes '%C3%A4' (URL-encoded).
        String urlEscapedString = '';
        for (Integer i = 0; i < hex.length(); i += 2) {
            urlEscapedString += '%' + hex.mid(i, 2);
        }
    
        // 3. URL-decode the string. Apex's urlDecode method can handle the
        //    encoding type, interpreting the bytes and converting them to a
        //    standard Apex UTF-8 string.
        String validUtf8 = EncodingUtil.urlDecode(urlEscapedString, 'ISO-8859-1');
        
        System.debug(validUtf8);


        Messaging.EmailFileAttachment csv = new Messaging.EmailFileAttachment();

        // Blob blobcsv = this.getData();
        DateTime now = DateTime.now();
        String filename = now.format('yyyyMMddhhmmss');
        csv.setFileName('OcdlaUpload'+filename+'.csv');
        csv.setBody(Blob.valueOf(validUtf8));
        csv.setContentType('text/csv');


        SendMailJob job = new SendMailJob();
        job.addCC(UserInfo.getUserEmail());
        // job.setOrgWideEmailAddress('info@ocdla.org');
        // job.addReportAttachment(report);
        job.setSubject(a.subject);
        job.setBody(a.token);
        job.send(a.toAddress, csv);

        return null;
    }



    
    public class SaasantAutomation {
        public Id reportId;
        public String toAddress;
        public String subject;
        public String token;
        
        public SaasantAutomation(Id reportId, String subject, String toAddress, String token) {
            this.reportId = reportId;
            this.subject = subject;
            this.toAddress = toAddress;
            this.token = token;
        }
        
        public override String toString() {
            return this.subject + '\n' + this.toAddress + '\n' + this.token;
        }
        
        public SelectOption toOption(Integer i) {
            return new SelectOption(String.valueOf(i), this.toString());
        }
    }
    
    
    public virtual PageReference doCancel() {
        
        // String theUrl = '/'+String.valueOf(this.sobjectId);
        
        return null;
    }
}