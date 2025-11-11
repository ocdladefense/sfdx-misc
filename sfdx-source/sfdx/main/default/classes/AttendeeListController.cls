global without sharing class AttendeeListController {

    
    
    public List<OrderItem> lines {public get; private set;}
    
    public Id eventId {get;set;}
    
    public String selectedProduct2Ids {get; set;}

    
    private static final String QUERY_FIELD_SEPARATOR = ', ';
    
    private static final String[] DEFAULT_ATTENDEE_FIELDS = new String[]{'Id', 'OrderItemNumber', 'OrderId', 'Contact__r.Name','Order.AccountId', 'Order.BillToContactId', 
        'Order.BillToContact.Email', 'Order.Account.Name',
        'Order.EffectiveDate','Order.OrderNumber', 'ConfirmationSentDate__c', 'Product2.Event__c', 'Description', 'UnitPrice',
        'Quantity', 'Data__c', 'FirstName__c','LastName__c', 'Contact__c', 'Email__c','Contact__r.FirstName', 'Contact__r.LastName', 'Contact__r.Email',
        'OcdlaMailingStateCode__c','Note_1__c', 'Note_2__c', 'Note_3__c', 'TotalPrice', 'Product2Id', 'Product2.Name', 'Product2.Forms__c'};


    
    // Constructor.
    public AttendeeListController(){
        Map<String,String> params = ApexPages.currentPage().getParameters();
        
        this.eventId = (Id)params.get('id');

        String theQuery = this.buildQuery(this.eventId);
        
        lines = Database.query(theQuery);
    }
    
    
    public PageReference doPost() {
        Map<String,String> params = ApexPages.currentPage().getParameters();
        
        // this.selectedProduct2Ids = '01tVJ0000027TVZYA2';//params.get('tickets');
		// this.selectedProduct2Ids = params.get('selectedProduct2Ids');
        
        List<Id> tickets = this.selectedProduct2Ids.split(',');


        String theQuery = this.buildQuery(this.eventId, tickets);
        lines = Database.query(theQuery);
        
        return null;
    }
    

    
    @testVisible
    private String buildQuery(Id eventId) {
        return this.buildQuery(eventId, null);
    }
    
    
    @testVisible
    private String buildQuery(Id eventId, List<Id> product2Ids) {

        
		String theQuery = 'SELECT '+ String.join(DEFAULT_ATTENDEE_FIELDS, QUERY_FIELD_SEPARATOR) + ' FROM OrderItem WHERE Product2.Event__c=:eventId ';
        if(null != product2Ids) {
            theQuery += 'AND Product2Id = :tickets ';
        }
        theQuery += 'ORDER BY Order.EffectiveDate DESC, ConfirmationSentDate__c DESC NULLS FIRST';
        
        return theQuery;
    }
    

    webservice static void saveOrderItem(OrderItem line) {
        System.debug(line);
        /*
         * OrderItem forUpdate = new OrderItem(Id=(Id)line.get('Id'));

        for(String prop : line.keySet()) {
            if('Id' == prop) continue;
            forUpdate.put(prop, line.get(prop));
        }
        */
        update line;
        
    }
	
    



    
}