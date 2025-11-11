public class EventManagerController {

    private Id eventId {get;private set;}
    
    public Event__c theEvent {get; private set;}
    
    public Contact me {get; private set;}
    
    public String profileName {get;private set;}
    
    public PageReference pageTemplate {get;private set;}
    
    public String pageDescription {get; private set;}
    
    private EventManagerConfig config {get; private set;}
    
    public Boolean eventManagerEnabled {get; private set;}
    
    private Id contactId {get;private set;}
    
    private Id lineId;
    
    
    /** Registration data **/
    public Boolean hasRegistrations;
    
    public List<Registration__c> registrations {get;private set;}
    
    
    /** Meals and Menu Items related to this Event **/     
    public Boolean hasMeals {get; private set;}
    
    public static List<Meal__c> meals {get; private set;}
    
    public static Map<String,List<MenuItem__c>> menuItems {get; private set;}
    
    
    /** Drop down for customer selection.
     * Contains short names and human-readable names of menu items to facilitate user-selection.
     * Takes the form of Map<String,String>{'beef'=>'Beef','chicken'=>'Chicken','vegan'=>'Vegan'};
	**/
    public static Map<Id,Map<String,String>> mealOptions {get; private set;}

    
    
    
    public String userProfileName {public get {
    	return [SELECT Id, Name FROM Profile WHERE Id = :UserInfo.getProfileId()].Name.toLowerCase().replace(' ','-');
    } private set;}
    
    
    
    /**
     * Fetch the list of Registrations that this customer can manage.
     * The constructor is responsible for collecting information about the Event, related Registrations (for the given Contact)
     *  and any Meals and MenuItems for this Event.
     * @constructor - EventManagerController()
     */
    public EventManagerController() {
        this.pageTemplate = Page.OcdlaPageTemplateStore;
        Map<String,String> params = new Map<String,String>();
		params.putAll(ApexPages.currentPage().getParameters());
        
        // This is an EventManager for a given Event; specify the Event's Id here.
		this.eventId = params.get('id'); 
        
        // Prepare to display information about this Event.
        this.theEvent = [SELECT Id, Name, EventManagerEnabled__c, EventManagerConfig__c FROM Event__c WHERE Id = :this.eventId];
        
        this.eventManagerEnabled = this.theEvent.EventManagerEnabled__c == True;

        this.config = (null == this.theEvent.EventManagerConfig__c || this.theEvent.EventManagerEnabled__c != True) ? null : (EventManagerConfig)JSON.deserialize(this.theEvent.EventManagerConfig__c,EventManagerConfig.class);
        
        // Identify the currently logged-in user.
		Id userId = UserInfo.getUserId();
        
        // Identify Registrations for the specified Contact; use this Contact.Id.
        this.contactId = params.get('contactId');
        
        // Override Contact with that related to the current user?
        // contactId = [SELECT ContactId FROM User WHERE Id = :userId].ContactId;
        this.me = null == contactId ? new Contact() : [SELECT Id, FirstName, LastName, Email FROM Contact WHERE Id = :contactId];
        
        // All Events start off with NO menu items.
        // An event can have multiple Meals (identified by Id) each with its own list of MenuItems.
		menuItems = new Map<String,List<MenuItem__c>>();
        
        List<PageComponent__c> pageElements = [SELECT Body__c FROM PageComponent__c WHERE Event__c = :this.eventId AND Name = 'EventManager' LIMIT 1];
        
		// For now let's only use the first; however we should plan.
        this.pageDescription = pageElements.size() == 0 ? 'This event doesn\'t yet have a description.' : pageElements[0].Body__c;

        
        // Collect any existing Registration__c data for this event and customer.
        // NOTE: eventId should never be null.
        this.registrations = null == this.contactId ? new List<Registration__c>{Registration.newFromBlank()} : this.loadRegistrations(eventId, contactId);
        
        
        // Collect any related Meal__c / MenuItem__c data for this event and customer.
        mealOptions = loadMenuItems(this.eventId);
        
        /** Is this necessary when managing a single event? **/
        List<OrderItem> tickets = [SELECT Id, Product2.Id, Product2.Event__c FROM OrderItem WHERE Product2.Event__c != null AND Order.BillToContactId = :contactId];
        List<Id> eventIds = new List<Id>();
        
        for(OrderItem line :tickets){
            eventIds.add(line.Product2.Event__c);
        }  
    }
    
    public ApexPages.Component getHelper() {
        
        if(!this.getHasHelper()) {
            return null;
        }
        
        Type t = Type.forName(this.config.serializer);
        EventManagerSerializer helper = (EventManagerSerializer)t.newInstance();
        
        return helper.getHelper();
    }
    
    public Boolean getHasHelper() {
        return this.config != null && this.config.serializer != null;
    }
    
    
    public Boolean getHasRegistrations() {
        return this.registrations.size() > 0;
    }
    
    
    public Boolean getHasMeals() {
        return meals.size() > 0;
    }
    
    



	/** Load the menu items for any Meals related to this event **/
    public Map<Id,Map<String,String>> loadMenuItems(Id eventId) {
        
        // These are the options displayed to the customer.
        // There may be more than one Meal so the page will loop through these and display the MenuItems
        // appropriate for that Meal (based on the Meal's internal Id).
   		Map<Id,Map<String,String>> mealOptions = new Map<Id,Map<String,String>>();
        
        Map<Id, Meal__c> tmpMeals = new Map<Id, Meal__c>([SELECT Id, Name, StartTime__c FROM Meal__c WHERE Event__c = :eventId ORDER BY StartTime__c ASC]);
		meals = tmpMeals.values();


        for(Id mealId : tmpMeals.keySet()) {
            menuItems.put(mealId,[SELECT Id, Name, ShortName__c, Description__c FROM MenuItem__c WHERE Meal__c = :mealId ORDER BY DisplayOrder__c ASC NULLS LAST]);
        }

		
        for(Id mealId : menuItems.keySet()) {
			Map<String,String> opts = new Map<String,String>();
            for(MenuItem__c menuItem : menuItems.get(mealId)) {
                opts.put(menuItem.ShortName__c,menuItem.Name);
            }
            
            mealOptions.put(mealId,opts);
        }
        
        return mealOptions;
    }
    
    
      
    
    public List<Registration__c> loadRegistrations(Id eventId, Id contactId) {
        
        List<Registration__c> regs = Database.query('SELECT Id, Contact__c, Order__c, OrderProduct__c, Event__c, Data__c, FirstName__c, LastName__c, Meal__c, Meal2__c, MealNotes__c, Meal2Notes__c FROM Registration__c WHERE Contact__c = :contactId AND Event__c = :eventId');
        
        if(regs.size() > 0) {
            return regs;
        }

        Registration__c reg = Registration.newFromContactAndEvent(eventId, contactId);   

          
        return null != reg ? new List<Registration__c>{reg} : new List<Registration__c>();
    }
    

    /** Gets called by JavaScript onchange event. 
     * One of the TODOs on this should be if the EventManager is enabled this could be passed two variables:
     *  1) eventId - Id of the event for which data is being submitted.
     *  2) contactId - Id of the contact for which data is being submitted.
     *  3) (optional) registrationId - Id of the Registration__c record that should be updated.
     * The point being that if 3) isn't there then we go ahead and do an INSERT and add a new registration record for the data.
	**/
    @RemoteAction
    public static Registration__c saveOrderLineData(Map<String,String> formData){


        Id regId = null;
        String formRegId = formData.get('Id');
        String formOrderId = formData.get('Order__c');
        String formContactId = formData.get('Contact__c');
        String formOrderProductId = formData.get('OrderProduct__c');
        String formEventId = formData.get('Event__c');
        String formFirstName = formData.get('FirstName__c');
        String formLastName = formData.get('LastName__c');
        String formDataJson = formData.get('Data__c');
        
        if(!String.isEmpty(formRegId)) {
        	regId = (Id)formData.get('Id');
        }
        
		Registration__c reg = null != regId ? new Registration__c(Id=regId) : new Registration__c();
        reg.put('Order__c', formOrderId);
        reg.OrderProduct__c = formOrderProductId;
        reg.Contact__c = formContactId;
		reg.FirstName__c = formFirstName;
        reg.LastName__c = formLastName;
        reg.Data__c = formDataJson;
        reg.Event__c = formEventId;
        
        // Perform further customized updates using the specified subclass of the EventManagerSerializer.class.
        if(null != formData.get('meal-Dinner')) {
            reg.Meal__c = (String)formData.get('meal-Dinner');
        }
            
            
		// Should this be an upsert?
        upsert reg;
        
        return reg; 
    }

    
    
    @TestVisible
    private class EventManagerConfig {
        public String serializer {get;set;}
        
        public EventManagerConfig() {}
    }


    
    
    public class InvalidParameterException extends Exception {}
}