global without sharing class ReportAttachment {

    
    private Id reportId;

    private String name;

    private Blob csvData;

    public Id getReportId() {
        return this.reportId;
    }

    public ReportAttachment(Id reportId) {
        this.reportId = reportId;
    }

    public ReportAttachment(Id reportId, String reportFilename) {
        this.reportId = reportId;
        this.name = reportFilename;
    }


    public String getMd5() {
        if(null == this.csvData) {
            throw new TypeException('CSV data is not available.');
        }
		Blob hash = Crypto.generateDigest('MD5', this.csvData);
		
        return EncodingUtil.base64Encode(hash);
    }


    public Boolean equalsHash(String md5) {
        return this.getMd5().equals(md5);
    }


    public void run() {
        ApexPages.PageReference r = new ApexPages.PageReference('/'+this.reportId);
        r.getParameters().put('csv', '1');

        this.csvData = Test.isRunningTest() ? Blob.valueOf('TEST REPORT') : r.getContent();
    }

    public Boolean isValid() {
        return this.csvData != null && !this.isHtml();
    }


    public Blob getData() {
        return this.csvData;
    }

    /**
     * Check if the body is HTML.  We should be expecting a CSV file.
     */
    public Boolean isHtml() {
        if(null == this.csvData) {
            return false;
        }

        String body = this.csvData.toString().trim();

        return body.startsWith('<!DOCTYPE');
    }
    

    


    public Messaging.EmailFileAttachment toEmailAttachment() {

        Messaging.EmailFileAttachment csv = new Messaging.EmailFileAttachment();


		Blob iso88591Blob = this.getData();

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

        csv.setFileName(this.name+'.csv');
        csv.setBody(Blob.valueOf(validUtf8));
        csv.setContentType('text/csv');

        return csv;
    }






}