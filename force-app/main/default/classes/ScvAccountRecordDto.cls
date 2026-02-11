@SuppressWarnings('PMD.FieldNamingConventions')// Fields must match JSON keys
global class ScvAccountRecordDto {
    public SObjectAttributesDto attributes;
    public String Id;   // match JSON key "Id"
    public String Name; // match JSON key "Name"

    global class SObjectAttributesDto {
        public String type;
        public String url;
    }        
}
