public class ContactSearchInvocable {

    @InvocableMethod(label='Search Contacts (SOSL)' description='Searches contacts using SOSL query string')
    public static List<Result> searchContacts(List<Request> requests) {
        List<Result> results = new List<Result>();

        for(Request req : requests) {
            Result r = new Result();

            try {
                // Validate input
                if(String.isBlank(req.soslQuery)) {
                    r.contacts = new List<Contact>();
                    r.resultCount = 0;
                    r.success = true;
                    results.add(r);
                    continue;
                }

                // Execute the SOSL query passed from Flow
                List<List<SObject>> searchResults = Search.query(req.soslQuery);

                if(searchResults != null && searchResults.size() > 0 && searchResults[0].size() > 0) {
                    r.contacts = (List<Contact>)searchResults[0];
                } else {
                    r.contacts = new List<Contact>();
                }

                r.resultCount = r.contacts.size();
                r.success = true;

            } catch(SoslException e) {
                r.contacts = new List<Contact>();
                r.resultCount = 0;
                r.success = false;
                r.errorMessage = 'SOSL Error: ' + e.getMessage();
            } catch(Exception e) {
                r.contacts = new List<Contact>();
                r.resultCount = 0;
                r.success = false;
                r.errorMessage = 'Error: ' + e.getMessage();
            }

            results.add(r);
        }

        return results;
    }

    public class Request {
        @InvocableVariable(required=true label='SOSL Query String' description='Complete SOSL query to execute')
        public String soslQuery;
    }

    public class Result {
        @InvocableVariable(label='Contacts Found' description='List of contacts returned by search')
        public List<Contact> contacts;

        @InvocableVariable(label='Number of Results' description='Count of contacts found')
        public Integer resultCount;

        @InvocableVariable(label='Search Successful' description='Whether search executed without errors')
        public Boolean success;

        @InvocableVariable(label='Error Message' description='Error message if search failed')
        public String errorMessage;
    }
}
