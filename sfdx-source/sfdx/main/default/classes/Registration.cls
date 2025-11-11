global class Registration {
 


    
    private static String[] fields = new String[]{
        'Id','Quantity','OrderId','Order.BillToContactId','Contact__r.Name','Contact__r.FirstName','Contact__r.LastName','Product2.AllowedRegistrations__c', 'Product2.Event__c',
        'FirstName__c','LastName__c','Order.OrderNumber','Data__c'
    };

   

    
    
    public static Boolean hasRegistrations(List<Id> orderIds) {
        if(null == orderIds) throw new RuntimeException('OrderId cannot be null.');
		List<Registration__c> regs = Database.query('SELECT Id FROM Registration__c WHERE Order__c = :orderIds');
        
        return regs.size() > 0;
    }
    
    webservice static Boolean hasRegistrations(Id orderId) {
        return hasRegistrations(new List<Id>{orderId});
    }
    
    
    webservice static List<Id> addSeats(List<Id> recordIds) {
        List<Registration__c> sources = Database.query('SELECT Id, Name, Order__c, OrderProduct__c, Event__c, Note1Override__c, Note2Override__c, Note4__c FROM Registration__c WHERE Id = :recordIds');
        List<Registration__c> targets = new List<Registration__c>();
        
        for(Registration__c reg :sources) {
        	Registration__c target = reg.clone(False, True);
            target.Note4__c = 'added seat';
            target.Event__c = reg.Event__c;
            targets.add(target);
        }
        
        insert targets;
        
        return new List<Id>(new Map<Id, Registration__c>(targets).keySet());
    }
    
 
    
    
    /**
- Manually send out Ken Morrow dinner selection emails.

- Last updated: 2024-11-15

- Ken Morrow tickets often go on sale before the menu is decided.  Links to the EventManager/meal selection for Ken Morrow are contained in the Product Confirmation emails for the Ken Morrow tickets.  Product confirms aren't activated until the menu is decided.  This script will send out Product Confirm emails to customers who purchased tickets before the menu was decided.
**/
    webservice static void sendEventManagerEmail(List<Id> recordIds) {
        
        MailClientBase client = new MailClient();  
        // TODO for Tuesday: get the name of the template from the related Event__r.EventManagerConfig__c.
        String templateName = 'Sunny Climate Reception';
        
        // Mailbox generator = new Mailbox();
        // generator.addMessage(new MailMessage('jbernal.web.dev@gmail.com', 'Test Mail', 'This is a test message'));
        EventManagerEmail generator = new EventManagerEmail();
        generator.setRecordIds(recordIds);
        generator.setTemplate(templateName);
        generator.getSampleWhoIdWhatId(null);
        
        List<Id> jobIds = client.sendAsync(generator);
    }
    
    
    
    webservice static void sendEventManagerEmailToAllOtherAttendees(List<Id> recordIds) {
        
        MailClientBase client = new MailClientTesting();  
        // TODO for Tuesday: get the name of the template from the related Event__r.EventManagerConfig__c.

        
        
        Id eventId = [SELECT Event__c FROM Registration__c WHERE Id = :recordIds LIMIT 1].Event__c;
        
        // List of Order Items Ids to send an email to.
       	List<Id> willSend = new List<Id>();
        
        // List of Contacts already sent to.
        List<Registration__c> tmps = [SELECT Id, Contact__c FROM Registration__c WHERE Event__c = :eventId];
        List<Id> sent = new List<Id>();
        for(Registration__c tmp:tmps) {
            if(null == tmp.Contact__c) continue;
            sent.add(tmp.Contact__c);
        }
        
        // Full list of attendees.
        Map<Id,OrderItem> lines = new Map<Id,OrderItem>([SELECT Id, Contact__c FROM OrderItem WHERE Product2.Event__c = :eventId AND Order.StatusCode = 'Activated']);
        
        // Build the different.
        for(OrderItem line:lines.values()) {
            if(null == line.Contact__c) continue;
            if(!sent.contains(line.Contact__c)) {
                willSend.add(line.Contact__c);
            }
        }

        String templateName = 'Sunny Climate Reception';
        // Mailbox generator = new Mailbox();
        // generator.addMessage(new MailMessage('jbernal.web.dev@gmail.com', 'Test Mail', 'This is a test message'));
        ContactEmail generator = new ContactEmail();
        generator.setRecordIds(willSend);
        generator.setTemplate(templateName);
       	// generator.getSampleWhoIdWhatId(null);

        if(willSend.size() > 0) {
        	List<Id> jobIds = client.sendAsync(generator);
        }
    }
    

    
    

    
    
    public static List<SObject> createRegistrations(Map<Id,Order> theOrders) {
        return createRegistrations(new List<Id>(theOrders.keySet()));
    }
    


    
    public static List<SObject> createRegistrations(List<Id> theOrders) {
        String query = String.join(fields,',');
        
        List<OrderItem> lines = Database.query('SELECT '+query+' FROM OrderItem WHERE OrderId = :theOrders');
    
        return createRegistrations(lines);
    }
    
    
    public static List<SObject> createRegistrationsFromOrderItemIds(List<Id> lineIds) {
        
        String query = String.join(fields,',');
        
        List<OrderItem> lines = Database.query('SELECT '+query+' FROM OrderItem WHERE Id = :lineIds');
    
        return createRegistrations(lines);
    }
    
    
    
    public static List<SObject> createRegistrations(List<OrderItem> lines) {
        
        List<Registration__c> regs = new List<Registration__c>();
        
        for(OrderItem line : lines){
            Integer allowed = (Integer)(line.Product2.AllowedRegistrations__c == null ? 1 : line.Product2.AllowedRegistrations__c);
            Integer numRegistrants = (Integer)(allowed * line.Quantity);
            JsonData data = new JsonData(line.Data__c);
        
            for(Integer x = 0; x < numRegistrants; x++){
                Map<String,String> d = data.get(x);
                Registration__c reg;
                reg = Registration.newFromOrderItem(line);
                reg.IsPrimary__c = True;
                regs.add(reg); 
            }
        }
        
        // Remove existing Registrations?
        
        insert regs;
        
        return regs;
    }
    
     
 
    public static Registration__c newFromOrderItem(OrderItem line) {
        Registration__c reg = newFromBlank();
        reg.Contact__c = null != line.Contact__c ? line.Contact__c : line.Order.BillToContactId;
        reg.FirstName__c = line.FirstName__c == null ? line.Contact__r.FirstName : line.FirstName__c;
        reg.LastName__c = line.LastName__c == null ? line.Contact__r.LastName : line.LastName__c;
        reg.OrderProduct__c = line.Id;
        reg.Order__c = line.OrderId;
        reg.Event__c = line.Product2.Event__c;
        
        return reg;
    }

    
  
    
    public static Registration__c newFromContactAndEvent(Id eventId, Id contactId) {
        
        if(null == eventId || null == contactId) {
            return null;
        }
        
        String query = String.join(fields,',');
        
        List<OrderItem> lines = Database.query('SELECT '+query+' FROM OrderItem WHERE Contact__c = :contactId AND Product2.Event__c = :eventId LIMIT 1');
    

        Registration__c reg = newFromBlank();
        reg.Event__c = eventId;
        
        OrderItem line = lines.size() == 0 ? null : lines[0];
        
        // No need to associate this Registration with an Order if there is no related Order.
        if(null == line) {
            return reg;
        }
        
        // reg.Name = line.Contact__r.Name;
        reg.FirstName__c = line.FirstName__c == null ? line.Contact__r.FirstName : line.FirstName__c;
        reg.LastName__c = line.LastName__c == null ? line.Contact__r.LastName : line.LastName__c;
        reg.Contact__c = contactId;
        reg.OrderProduct__c = line.Id;
        reg.Order__c = line.OrderId;
        reg.Event__c = line.Product2.Event__c;
        
        return reg;
    }
    
    
    public static Registration__c newFromBlank() {
        Registration__c reg = new Registration__c();
        reg.FirstName__c = '';
        reg.LastName__c = '';
        
        return reg;
    }
    

    
    
    
    

    @testVisible
    private static Boolean isEmpty(String firstName) {
		return null == firstName || ''== firstName.trim();
    }
    

    
    public static Boolean hasEventTickets(Id orderId, Id eventId) {
        return hasEventTickets(new List<Id>{orderId}, new List<Id>{eventId});
    }
    
    
    public static Boolean hasEventTickets(List<Id> orderIds, List<Id> eventIds) {
        List<OrderItem> lines = [SELECT Id FROM OrderItem WHERE OrderId = :orderIds AND Product2.Event__c = :eventIds];
        
        return lines.size() > 0;  
    }
    
    
    public static Boolean hasEventTickets(List<Id> orderIds) {
        List<Id> eventIds = new List<Id>();
        
        if(null == orderIds || orderIds.size() == 0) return False;
        
		List<OrderItem> lines = [SELECT Id, Product2.Event__c FROM OrderItem WHERE OrderId = :orderIds AND Product2.Event__c != null];
        
        for(OrderItem line : lines) {
            eventIds.add(line.Product2.Event__c);
        }
        
        return hasEventTickets(orderIds, eventIds);
    }

    

    public class RuntimeException extends Exception{}
    
}