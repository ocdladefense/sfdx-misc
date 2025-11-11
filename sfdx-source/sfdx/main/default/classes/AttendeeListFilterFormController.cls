public class AttendeeListFilterFormController {

    
    public Id eventId {get;set;}
    
    
    public List<SelectOption> getEvents() {
        Date p1 = System.today().addDays(-7);
        Date today = System.today();
		Date past = Date.newInstance(2022,1,1);
        
        List<Event__c> recent = [SELECT Id, Name, Start_Date__c FROM Event__c WHERE Start_Date__c >= :p1 ORDER BY Name ASC LIMIT 20];        
        List<Event__c> events = [SELECT Id, Name, Start_Date__c FROM Event__c WHERE Start_Date__c >= :past ORDER BY Name ASC, Start_Date__c DESC ];

        List<SelectOption> eventOptions = new List<SelectOption>();
        
        
		eventOptions.add(new SelectOption('','-- RECENT EVENTS --'));
        
        for(Event__c e : recent){
            String theDate = e.Start_Date__c.format('MMM d');
            eventOptions.add(new SelectOption(e.Id,theDate + ' - ' + e.Name));
        }

        
		eventOptions.add(new SelectOption('',''));        
		eventOptions.add(new SelectOption('','-- ALL EVENTS --'));
        
        // If the event is already listed as recent then make it disabled.
        for(Event__c e : events){
            SelectOption opt = recent.contains(e) ? new SelectOption(e.Id + '-Z', e.Name + ' (see above)', True) : new SelectOption(e.Id,e.Name);
            eventOptions.add(opt);
        }
        

        
        return eventOptions;
    }
    
    
    
    

    public List<Product2> getTickets() { 
        // query for the name of product related to the specified event.
        List<Product2> products = new List<Product2>();
        
        if(null == this.eventId){
            return products;
        }
		List<Product2> addProducts = [SELECT Id, Name FROM Product2 WHERE Event__c = :this.eventId AND IsAddOn__c != True];
        
        products.addAll(addProducts);
        
        return products;
    }

}