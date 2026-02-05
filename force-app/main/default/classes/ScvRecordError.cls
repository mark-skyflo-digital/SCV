@SuppressWarnings('PMD.AvoidGlobalModifier')// Component of API contract
global class ScvRecordError{
    public String errorMessage{
        get;
        private set;
    }
    public String errorStatusCode{
        get;
        private set;
    }      
    public List<String> errorFields{
        get;
        private set;
    }
    
    public ScvRecordError(String errorMessage, String errorStatusCode, List<String> errorFields){
        this.errorMessage = errorMessage;
        this.errorStatusCode = errorStatusCode;
        this.errorFields = errorFields;
    }
    
}