@isTest
public class AttendeeListTest {
  
          
    private static String recordPrefix = 'TEST004';
    
    public Event__c evt;   
    
    public Account a;  
    
    public Product2 p;     
     
    public Order o;
    
    public Event__c e;
    
    List<OrderItem> lines; 
    
    public PricebookEntry entry;
    
    public OrderItem theLine;
    
       
     
    public AttendeeListTest(){
        System.assertNotEquals(null, recordPrefix, 'RecordId prefix should not be NULL.');
        String filter = '%'+recordPrefix+'%';
        this.a = [SELECT Id, Name FROM Account WHERE Name = :recordPrefix LIMIT 1];
        
        Contact c = [SELECT Id FROM Contact LIMIT 1];
        
        this.p = [SELECT Id, Name, ProductCode, GrantField__c, GrantValue__c FROM Product2 WHERE Name LIKE :filter LIMIT 1];
		this.p.GrantField__c = 'Note_1__c';
        this.p.GrantValue__c = 'HC';
        upsert this.p;
        
        List<PricebookEntry> entries = [SELECT Id FROM PricebookEntry WHERE Product2Id = :this.p.Id];
		entry = entries[0];
        
        this.o = [SELECT Id, OrderNumber, OpportunityId FROM Order LIMIT 1];
        
        this.e = [SELECT Id FROM Event__c LIMIT 1];
        this.p.Event__c = e.Id;
		upsert p;

        
        this.lines = [SELECT Id, Description, PricebookEntryId, ParentLineId__c, UnitPrice, TotalPrice, Quantity, Contact__c,
                      FirstName__c, LastName__c FROM OrderItem WHERE OrderId = :this.o.Id];
       	
        theLine = new OrderItem(PricebookEntryId = entries[0].Id,UnitPrice = 45.00,Quantity=1.0);
        theLine.OrderId = this.o.Id;
        theLine.ParentLineId__c = this.lines[0].Id;
        theLine.Contact__c = c.Id;
        insert theLine;
    }
    
    
    @testSetup
    private static void setup() {
        testSetup();
    }
    
    private static void testSetup(){
        System.assertNotEquals(null, recordPrefix, 'RecordId prefix should not be NULL.');
        ClickpdxTest.setup(recordPrefix);        
    }
    

    
    @isTest
    static void loadOrderItems() {
		AttendeeListTest context = new AttendeeListTest();

         
        Test.startTest();
		
        PageReference viewing = Page.AttendeeList;
        viewing.getParameters().put('id',context.e.Id);
        Test.setCurrentPage(viewing);
        
        AttendeeListController listToView = new AttendeeListController();
		listToView.selectedProduct2Ids = '';
        listToView.doPost();
        
        Test.stopTest();
    }
    
    @isTest
    static void foobar() {
        
        AttendeeListTest context = new AttendeeListTest();
        
		AttendeeListFilterFormController comp = new AttendeeListFilterFormController();
        comp.eventId = context.e.Id;
        comp.getEvents();
        comp.getTickets();

    }
    
    
    @isTest
    static void loadAllOrderItems() {
		AttendeeListTest context = new AttendeeListTest();

         
        Test.startTest();
		
        PageReference viewing = Page.AttendeeList;
        Test.setCurrentPage(viewing);
        
        AttendeeListController listToView = new AttendeeListController();

        Test.stopTest();
    }
     
    @isTest
    static void testTicketTypes(){
		AttendeeListTest context = new AttendeeListTest();

         
        Test.startTest();
		
        PageReference viewing = Page.AttendeeList;
        viewing.getParameters().put('id',context.e.Id);
        Test.setCurrentPage(viewing);
        
        // ClickpdxOrderItems listToView = new ClickpdxOrderItems();
        // List<Product2> ticketTypes = listToView.getTicketTypes();

        Test.stopTest();
    }
    
    @isTest
    static void testFilterByProductId(){
		AttendeeListTest context = new AttendeeListTest();

         
        Test.startTest();
		
        PageReference viewing = Page.AttendeeList;
        viewing.getParameters().put('id',context.e.Id);
        viewing.getParameters().put('product2Id',context.p.Id);
        Test.setCurrentPage(viewing);
        
        // AttendeeListController listToView = new AttendeeListController();
        // List<Product2> ticketTypes = listToView.getTicketTypes();

        Test.stopTest();
    }


    

    
    
}