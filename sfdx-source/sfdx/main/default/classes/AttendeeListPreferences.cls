public class AttendeeListPreferences {

    
    
    
    public void setAppPreference(String appId, AttendeeListView settings) {
			Cookie appPreferences;
			Integer THIRTY_DAYS = 86400 * 30;
			String js;

			js = JSON.serialize(settings);
			
			String sortColumnName;
			String sortOrder = 'ASC';
			
        if(null != js){
			appPreferences = new Cookie(appId, js, null, THIRTY_DAYS, False);
        }
			// Set the new cookie for the page
			ApexPages.currentPage().setCookies(new Cookie[]{appPreferences});
    }
    
    
    
    
    public AttendeeListView getAppPreferences(){
        Map<String,System.Cookie> cookies;
		System.Cookie prefs;
        String js;
        
        cookies = ApexPages.currentPage().getCookies();
        prefs = cookies.get('appPreferences');
        if(null == prefs) return new AttendeeListView();
        
        js = prefs.getValue();
        
        if(null == js) return new AttendeeListView();
        return (AttendeeListView)JSON.deserialize(js, AttendeeListView.class);
    }
    
}