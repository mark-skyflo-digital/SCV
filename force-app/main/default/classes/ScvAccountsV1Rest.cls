@RestResource(urlMapping='/v1/bg/uid-accounts')
global with sharing class ScvAccountsV1Rest {

    @HttpPost
    global static void doPost() {
        String raw = RestContext.request.requestBody.toString();
        //System.debug('raw: ' + raw);
        RequestDto request = (RequestDto) JSON.deserialize(raw, RequestDto.class);
        //System.debug('request: ' + request);

        //ScvUidResolutionService surs = new ScvUidResolutionService();
        //List<ResponseDto> results = getResult(surs.getResolvedAccountUids(parseAccounts(request.records)));
        List<ResponseDto> results = getMockResult(request);

        RestContext.response.addHeader('Content-Type', 'application/json');
        RestContext.response.responseBody = Blob.valueOf(serializeResponse(results));
    }

    //TEMP - mock response
    private static List<ResponseDto> getMockResult(RequestDto request ){
        List<ResponseDto> results = new List<ResponseDto>();
        for(RecordDto rDto : request.records){
            results.add(new ResponseDto(rDto.Id, '[MOCK UID]', '[MOCK masterCrmId]', new List<ScvRecordError>()));
        }

        return results;
    }
    
    //Utils
    private static String serializeResponse(List<ResponseDto> results){
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartArray();
        
        for(ResponseDto rDto : results){
            gen.writeStartObject();
            gen.writeStringField('Id', rDto.id);
            gen.writeStringField('SCV_UID__c', rDto.uid);
            gen.writeStringField('masterCrmId', rDto.masterCrmId);
            gen.writeFieldName('recordErrors');
            gen.writeObject(rDto.recordErrors);
            gen.writeEndObject();
        }
        gen.writeEndArray();
            
        return gen.getAsString();
    }
    
    /*
    private static List<ResponseDto> getResult(List<ScvUidResolutionService.ResolutionResult> canonicalResults){
        List<ResponseDto> result = new List<ResponseDto>();
        for(ScvUidResolutionService.ResolutionResult canonicalResult : canonicalResults){
            result.add(new ResponseDto(canonicalResult.Id, canonicalResult.resolvedRecordUid, canonicalResult.recordErrors));
        }
        return result;
    }*/

    
    private static List<Account> parseAccounts(List<RecordDto> recordDtos){
        List<Account> result = new List<Account>();
		//System.debug('recordDtos: ' + recordDtos);
        for (RecordDto rDto : recordDtos) {
            Account acc = new Account();
            acc.Id = rDto.Id;
            acc.Name = rDto.Name;
            result.add(acc);
        }
        return result;
    }
    //

    //DTOs
    global class RequestDto {
        public Integer totalSize;
        public Boolean done;
        public List<RecordDto> records;
    }

    @SuppressWarnings('PMD.FieldNamingConventions')// Fields must match JSON keys
    global class RecordDto {
        public SObjectAttributesDto attributes;
        public String Id;   // match JSON key "Id"
        public String Name; // match JSON key "Name"
    }

    global class SObjectAttributesDto {
        public String type;
        public String url;
    }
    
    global class ResponseDto{
        String id{
            private set;
            get;
        }
        String uid{
            private set;
            get;
        }
        String masterCrmId{
            private set;
            get;
        }
        List<ScvRecordError> recordErrors{
            private set;
            get;
        }
        
        public ResponseDto(String id, String uid, String masterCrmId, List<ScvRecordError> recordErrors){
            this.id = id; 
            this.uid = uid;
            this.masterCrmId = masterCrmId;
            this.recordErrors = recordErrors;
        }
    }
    //

}