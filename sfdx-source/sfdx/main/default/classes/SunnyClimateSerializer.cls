public class SunnyClimateSerializer extends EventManagerSerializer {

    public String selectedQty { get; set; }
    
    public Map<String,String> opts {get; private set;}
    
    public String[] keys;
      
    

    public SunnyClimateSerializer() {
        
        this.opts = new Map<String,String>();
        opts.put('','Choose One');
        opts.put('0','I won\'t be going');
        opts.put('1','Myself');
        opts.put('2','Myself and one guest');
        // opts.put('3','Me and 2 guests');
        // opts.put('4','Me and 3 guests');
    }

    
    public Set<String> getKeys() {
        return this.opts.keySet();
    }
    
    
    public override ApexPages.Component getHelper() {
        Component.SunnyClimateSerializer comp = new Component.SunnyClimateSerializer(); 
        comp.expressions.theData = '{!r.Data__c}';
        return comp;
    }
}