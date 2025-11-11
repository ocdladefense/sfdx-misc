@isTest
public class ReportAttachmentTest {

    
    @testSetup
    private static void doTestSetup() {

    }    
      
          
    @isTest
    private static void doTest() {
         
        PageReference thePage = Page.ReportAttachment;
        ReportAttachmentController con;
        
        Map<String,String> params = thePage.getParameters();
        params.put('id', '00OVJ000001KcJt');

        
        Test.setCurrentPage(thePage);
		con = new ReportAttachmentController();
		con.getOptions();
        con.doSubmit();
        con.doCancel();
        
        // RichTextEditorException e = new RichTextEditorException('There was an error.');
    }
    
}