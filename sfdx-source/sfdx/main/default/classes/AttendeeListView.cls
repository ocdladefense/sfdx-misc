public class AttendeeListView {
        
        public String listId;
        
        public String orderColumn;
        
        public String order;
        
        public String productFilter;
        
        public String nullOrder;
        
        public AttendeeListView(){
            this.order = 'ASC';
            this.listId = null;
            this.productFilter = null;
            this.orderColumn = 'Order.EffectiveDate';
            this.nullOrder = ' NULLS FIRST ';
        }
        
        public AttendeeListView(Map<String,String> params){
            this.listId = params.get('eventId');
            this.orderColumn = params.get('orderBy');
            this.order = params.get('order');
            this.productFilter = params.get('product2Id');
        }
    }